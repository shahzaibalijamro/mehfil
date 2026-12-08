import 'package:app/controllers/auth_controller.dart';
import 'package:app/controllers/event_controller.dart';
import 'package:app/controllers/guest_book_controller.dart';
import 'package:app/controllers/guest_home_controller.dart';
import 'package:app/controllers/theme_controller.dart';
import 'package:app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.put(ThemeController());
    Get.put(AuthController());
    Get.put(GuestBookController());
    Get.put(EventController());
    Get.put(GuestHomeController());
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('App loads Splash, transitions to Welcome, and opens Host Login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MyApp());
    expect(find.text('Mehfil'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Mehfil'), findsOneWidget);
    await tester.tap(find.text('Continue as Host'));
    await tester.pumpAndSettle();

    expect(find.text('HOST PANEL'), findsOneWidget);
    expect(find.text('Log in'), findsWidgets);
  });
}
