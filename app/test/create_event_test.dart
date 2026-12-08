import 'dart:convert';

import 'package:app/constants/app_pages.dart';
import 'package:app/controllers/auth_controller.dart';
import 'package:app/controllers/event_controller.dart';
import 'package:app/controllers/guest_book_controller.dart';
import 'package:app/controllers/theme_controller.dart';
import 'package:app/models/location_selection.dart';
import 'package:app/services/geocoding_service.dart';
import 'package:app/theme/app_theme.dart';
import 'package:app/views/auth/widgets/custom_button.dart';
import 'package:app/views/host/events/create_event_view.dart';
import 'package:app/views/host/events/location_picker_view.dart';
import 'package:app/views/host/events/widgets/event_input_field.dart';
import 'package:app/views/host/events/widgets/map_pin_card.dart';
import 'package:app/views/host/events/widgets/timeline_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';

Widget _wrap(Widget child) {
  return GetMaterialApp(
    theme: AppTheme.lightTheme,
    darkTheme: AppTheme.darkTheme,
    getPages: AppPages.routes,
    home: child,
  );
}

void main() {
  setUp(() {
    Get.testMode = true;
    Get.put(ThemeController());
    Get.put(AuthController());
    Get.put(GuestBookController());
    Get.put(EventController());
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('CreateEventView uses single Event date picker and dismisses keyboard on tap outside', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const CreateEventView()));
    await tester.pumpAndSettle();

    // Single Event date field replaces Day / Month / Year fields.
    expect(find.text('Event date'), findsOneWidget);
    expect(find.text('Day'), findsNothing);
    expect(find.text('Month'), findsNothing);
    expect(find.text('Year'), findsNothing);
    expect(find.byType(MapPinCard), findsOneWidget);
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.text('Tap map to select venue location'), findsOneWidget);
    expect(find.text('Venue name'), findsOneWidget);

    // Focus a text field, then tap outside to dismiss keyboard/focus.
    final hostNameField = find.byType(TextFormField).first;
    final hostNameFocusNode =
        tester.widget<EditableText>(find.byType(EditableText).first).focusNode;
    await tester.tap(hostNameField);
    await tester.pump();
    expect(hostNameFocusNode.hasFocus, isTrue);

    await tester.tap(find.text('Create new event'));
    await tester.pump();
    expect(hostNameFocusNode.hasFocus, isFalse);

    // Tapping Event date opens the native date picker; confirm a date.
    final eventDateField = find.widgetWithText(EventInputField, 'Event date');
    await tester.ensureVisible(eventDateField);
    await tester.pumpAndSettle();
    await tester.tap(eventDateField);
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Fill host name and submit.
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 500));
    await tester.pumpAndSettle();
    await tester.enterText(hostNameField, 'Umer Ali');

    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    final venueField = find.byType(TextFormField).last;
    await tester.enterText(venueField, 'Royal Banquet');
    await tester.pump();

    final createBtn = find.widgetWithText(CustomButton, 'Create event');
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    final events = Get.find<EventController>().events;
    expect(events, hasLength(1));
    expect(events.first.hostName, 'Umer Ali');
    expect(events.first.venue, 'Royal Banquet');
  });

  testWidgets('MapPinCard shows default map and updates for custom selection', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: MapPinCard(onTap: () {}),
        ),
      ),
    );
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.text('Tap map to select venue location'), findsOneWidget);
    expect(find.text('Select'), findsOneWidget);

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: MapPinCard(
            selectedLocation: const LatLng(24.8607, 67.0011),
            venueName: 'Frere Hall',
            onTap: () {},
          ),
        ),
      ),
    );
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.text('Frere Hall'), findsOneWidget);
    expect(find.text('Change'), findsOneWidget);
  });

  testWidgets('CreateEventView navigates to LocationPickerView on MapPinCard tap and receives selection', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const CreateEventView()));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -450));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(MapPinCard));
    await tester.pumpAndSettle();

    expect(find.byType(LocationPickerView), findsOneWidget);
    await tester.tap(find.text('Use this location'));
    await tester.pumpAndSettle();

    expect(find.byType(CreateEventView), findsOneWidget);
    expect(find.text('Change'), findsOneWidget);
  });

  testWidgets('TimelineCard Venue tab shows FlutterMap when coordinates are present', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const Scaffold(
          body: TimelineCard(
            activeTab: 2,
            venue: 'Pearl Continental',
            latitude: 24.8482,
            longitude: 67.0245,
          ),
        ),
      ),
    );

    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.text('Venue Information'), findsOneWidget);
    expect(find.text('Pearl Continental'), findsOneWidget);
  });

  testWidgets('CreateEventView requires host name and date before creating event', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const CreateEventView()));
    await tester.pumpAndSettle();

    final createBtn = find.widgetWithText(CustomButton, 'Create event');
    await tester.ensureVisible(createBtn);
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Missing Details'), findsOneWidget);
    expect(Get.find<EventController>().events, isEmpty);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('LocationPickerView returns LocationSelection on Use this location', (
    tester,
  ) async {
    LocationSelection? picked;

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () async {
                  picked = await Get.to<LocationSelection>(
                    () => const LocationPickerView(),
                    arguments: const LocationPickerArgs(
                      initialSelection: LatLng(24.8607, 67.0011),
                      initialVenueName: 'Karachi Expo',
                    ),
                  );
                },
                child: const Text('Open Picker'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Picker'));
    await tester.pumpAndSettle();

    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.text('Karachi Expo'), findsOneWidget);

    await tester.tap(find.text('Use this location'));
    await tester.pumpAndSettle();

    expect(picked, isNotNull);
    expect(picked!.venueName, 'Karachi Expo');
    expect(picked!.point.latitude, closeTo(24.8607, 0.001));
    expect(picked!.point.longitude, closeTo(67.0011, 0.001));
  });

  testWidgets('LocationPickerView searches on change and animates to selected result', (
    tester,
  ) async {
    final geocoding = GeocodingService(
      client: MockClient((request) async {
        if (request.url.path == '/search') {
          return http.Response(
            jsonEncode([
              {
                'lat': '24.8473',
                'lon': '67.0329',
                'display_name': 'Frere Hall, Fatima Jinnah Road, Karachi',
              },
            ]),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'name': 'Karachi',
            'display_name': 'Karachi, Sindh, Pakistan',
            'address': {'city': 'Karachi'},
          }),
          200,
        );
      }),
    );
    addTearDown(geocoding.dispose);

    await tester.pumpWidget(
      _wrap(LocationPickerView(geocodingService: geocoding)),
    );
    await tester.pump(const Duration(milliseconds: 200));

    await tester.enterText(
      find.widgetWithText(TextField, 'Search for a venue or place'),
      'Frere',
    );
    // Debounce is 600ms; pump past it plus network/throttle.
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();

    expect(find.text('Frere Hall, Fatima Jinnah Road, Karachi'), findsWidgets);

    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();

    // Results list closes and bottom address card shows the selected venue.
    expect(find.byType(ListTile), findsNothing);
    expect(find.text('Frere Hall, Fatima Jinnah Road, Karachi'), findsOneWidget);
  });
}
