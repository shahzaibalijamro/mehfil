import 'dart:convert';
import 'dart:io';

import 'package:app/constants/app_pages.dart';
import 'package:app/controllers/auth_controller.dart';
import 'package:app/controllers/event_controller.dart';
import 'package:app/controllers/guest_book_controller.dart';
import 'package:app/controllers/guest_home_controller.dart';
import 'package:app/controllers/theme_controller.dart';
import 'package:app/theme/app_theme.dart';
import 'package:app/views/guest/events/guest_event_detail_view.dart';
import 'package:app/views/host/events/manage_event_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// Valid 1x1 transparent PNG bytes so Image.file renders cleanly in widget tests.
final List<int> _samplePngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

Widget _wrap(Widget child) {
  return GetMaterialApp(
    theme: AppTheme.lightTheme,
    darkTheme: AppTheme.darkTheme,
    getPages: AppPages.routes,
    home: child,
  );
}

String _createTempImageFileSync(Directory dir, String name) {
  final file = File('${dir.path}${Platform.pathSeparator}$name');
  file.writeAsBytesSync(_samplePngBytes, flush: true);
  return file.path;
}

void main() {
  late Directory tempDir;
  late String path1;
  late String path2;
  late String path3;

  setUp(() {
    Get.testMode = true;
    Get.put(ThemeController());
    Get.put(AuthController());
    Get.put(GuestBookController());
    Get.put(EventController());
    Get.put(GuestHomeController());
    tempDir = Directory.systemTemp.createTempSync('mehfil_photos_test_');
    path1 = _createTempImageFileSync(tempDir, 'img1.png');
    path2 = _createTempImageFileSync(tempDir, 'img2.png');
    path3 = _createTempImageFileSync(tempDir, 'img3.png');
  });

  tearDown(() {
    Get.reset();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test(
    'EventController.addPhotosToEvent updates AppEvent immediately, deduplicates, and syncs to GuestHomeController',
    () {
      final eventController = Get.find<EventController>();
      final guestHomeController = Get.find<GuestHomeController>();

      final created = eventController.createEvent(
        hostName: 'Umer Ali',
        email: 'umer@example.com',
        phone: '+923001234567',
        eventDate: DateTime(2026, 12, 20),
        totalGuests: 40,
        guestsPerTable: 8,
        functionType: 'Wedding',
        venue: 'Pearl Continental',
      );

      expect(created.photoPaths, isEmpty);

      eventController.addPhotosToEvent(created.id, [
        '/tmp/photo1.png',
        '  ',
        '/tmp/photo2.png',
        '/tmp/photo1.png',
      ]);

      final updated = eventController.getById(created.id)!;
      expect(updated.photoPaths, ['/tmp/photo1.png', '/tmp/photo2.png']);

      // Appending another batch keeps existing order and avoids duplicates.
      eventController.addPhotosToEvent(created.id, [
        '/tmp/photo2.png',
        '/tmp/photo3.png',
      ]);

      expect(
        eventController.getById(created.id)!.photoPaths,
        ['/tmp/photo1.png', '/tmp/photo2.png', '/tmp/photo3.png'],
      );

      final guestItem = guestHomeController.getById(created.id)!;
      expect(
        guestItem.photoPaths,
        ['/tmp/photo1.png', '/tmp/photo2.png', '/tmp/photo3.png'],
      );

      // Removing a photo updates AppEvent and GuestHomeController immediately.
      eventController.removePhotoFromEvent(created.id, 1);
      expect(
        eventController.getById(created.id)!.photoPaths,
        ['/tmp/photo1.png', '/tmp/photo3.png'],
      );
      expect(
        guestHomeController.getById(created.id)!.photoPaths,
        ['/tmp/photo1.png', '/tmp/photo3.png'],
      );
    },
  );

  testWidgets(
    'Host ManageEventView Photos tab uploads multiple photos, opens full-screen viewer, and removes photos',
    (tester) async {
      final eventController = Get.find<EventController>();
      final event = eventController.createEvent(
        hostName: 'Umer Ali',
        email: 'umer@example.com',
        phone: '+923001234567',
        eventDate: DateTime(2026, 12, 25),
        totalGuests: 50,
        guestsPerTable: 10,
        functionType: 'Wedding',
        venue: 'Grand Banquet',
      );

      var pickCallCount = 0;
      await tester.pumpWidget(
        _wrap(
          ManageEventView(
            pickPhotos: () async {
              pickCallCount++;
              if (pickCallCount == 1) {
                return [path1, path2];
              }
              return [path3];
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Photos tab
      final photosTab = find.text('Photos');
      await tester.ensureVisible(photosTab);
      await tester.tap(photosTab);
      await tester.pumpAndSettle();

      expect(find.text('Event Gallery'), findsOneWidget);
      expect(find.text('Upload photos'), findsOneWidget);

      // Upload first batch (2 photos)
      final uploadBtn = find.text('Upload photos');
      await tester.ensureVisible(uploadBtn);
      await tester.tap(uploadBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Immediately persisted on AppEvent without tapping "Save changes"
      expect(eventController.getById(event.id)!.photoPaths, [path1, path2]);
      expect(find.text('2 photos'), findsOneWidget);
      expect(find.text('Add photos'), findsOneWidget);
      expect(find.byType(GridView), findsOneWidget);
      expect(find.byType(Image), findsNWidgets(2));

      // Drain snackbar timer cleanly
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Add a third photo
      final addBtn = find.text('Add photos');
      await tester.ensureVisible(addBtn);
      await tester.tap(addBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        eventController.getById(event.id)!.photoPaths,
        [path1, path2, path3],
      );
      expect(find.text('3 photos'), findsOneWidget);
      expect(find.byType(Image), findsNWidgets(3));

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Tap first photo to open full-screen viewer
      await tester.tap(find.byType(Image).first);
      await tester.pumpAndSettle();

      expect(find.text('1 / 3'), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);

      // Remove current photo from full-screen viewer
      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        eventController.getById(event.id)!.photoPaths,
        [path2, path3],
      );
      expect(find.text('1 / 2'), findsOneWidget);

      // Close full-screen viewer
      await tester.tap(find.byIcon(Icons.close_rounded).first);
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.text('2 photos'), findsOneWidget);

      // Remove another photo directly from the grid tile remove button
      await tester.tap(find.byIcon(Icons.close_rounded).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(eventController.getById(event.id)!.photoPaths, [path3]);
      expect(find.text('1 photo'), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'GuestEventDetailView Photos tab displays uploaded photos in read-only mode and empty state when none exist',
    (tester) async {
      final eventController = Get.find<EventController>();
      final guestHomeController = Get.find<GuestHomeController>();

      final event = eventController.createEvent(
        hostName: 'Umer Ali',
        email: 'umer@example.com',
        phone: '+923001234567',
        eventDate: DateTime(2026, 12, 28),
        totalGuests: 30,
        guestsPerTable: 6,
        functionType: 'Birthday',
        venue: 'Garden Lawn',
      );

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => Get.toNamed(
                    AppPages.routes
                        .firstWhere((r) => r.name == '/guest-event-detail')
                        .name,
                    arguments: guestHomeController.getById(event.id),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Switch to Photos tab -> read-only empty state
      final photosTab = find.text('Photos');
      await tester.ensureVisible(photosTab);
      await tester.tap(photosTab);
      await tester.pumpAndSettle();

      expect(find.text('Event Gallery'), findsOneWidget);
      expect(
        find.text('No photos have been shared for this event yet.'),
        findsOneWidget,
      );
      expect(find.text('Upload photos'), findsNothing);
      expect(find.text('Add photos'), findsNothing);

      // Host adds photos -> Guest view updates reactively in read-only mode
      eventController.addPhotosToEvent(event.id, [path1, path2]);
      await tester.pumpAndSettle();

      expect(find.text('2 photos'), findsOneWidget);
      expect(find.byType(GridView), findsOneWidget);
      expect(find.byType(Image), findsNWidgets(2));
      expect(find.text('Upload photos'), findsNothing);
      expect(find.text('Add photos'), findsNothing);
      expect(find.byIcon(Icons.close_rounded), findsNothing);
      expect(find.byType(GuestEventDetailView), findsOneWidget);

      // Guest can view full-screen photo without delete action
      await tester.tap(find.byType(Image).first);
      await tester.pumpAndSettle();
      expect(find.text('1 / 2'), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
    },
  );
}
