import 'package:app/constants/app_pages.dart';
import 'package:app/controllers/auth_controller.dart';
import 'package:app/controllers/event_controller.dart';
import 'package:app/controllers/guest_book_controller.dart';
import 'package:app/controllers/guest_home_controller.dart';
import 'package:app/controllers/invitation_controller.dart';
import 'package:app/controllers/theme_controller.dart';
import 'package:app/services/invite_share_service.dart';
import 'package:app/theme/app_theme.dart';
import 'package:app/views/guest/home/home_screen.dart';
import 'package:app/views/host/guest-book/guest_book_screen.dart';
import 'package:app/views/host/guest-book/widgets/guest_list_card.dart';
import 'package:app/views/host/guest-book/widgets/invite_share_sheet.dart';
import 'package:app/views/host/invitation/widgets/invitation_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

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
    Get.put(GuestHomeController());
  });

  tearDown(() {
    Get.reset();
  });

  test(
    'AuthController generates unique guest credentials when email is blank and reuses account for matching email',
    () {
      final auth = Get.find<AuthController>();

      final first = auth.registerOrGetGuestAccount(fullName: 'Sarah Ahmed');
      expect(first.email, 'sarah.ahmed@mehfil.guest');
      expect(first.password.length, greaterThanOrEqualTo(8));

      final secondSameName = auth.registerOrGetGuestAccount(
        fullName: 'Sarah Ahmed',
      );
      expect(secondSameName.email, 'sarah.ahmed2@mehfil.guest');
      expect(secondSameName.id, isNot(first.id));

      final reused = auth.registerOrGetGuestAccount(
        fullName: 'Sarah A.',
        email: 'SARAH.AHMED@mehfil.guest',
      );
      expect(reused.id, first.id);
      expect(reused.password, first.password);
    },
  );

  test(
    'InvitationController links to AppEvent, saves custom card, and InviteShareService builds credentials message',
    () {
      final eventCtrl = Get.find<EventController>();
      final guestBook = Get.find<GuestBookController>();
      final invCtrl = Get.put(InvitationController());

      final event = eventCtrl.createEvent(
        hostName: 'Umer Ali',
        email: 'umer@example.com',
        phone: '+923001234567',
        eventDate: DateTime(2026, 12, 24),
        totalGuests: 80,
        guestsPerTable: 8,
        functionType: 'Wedding',
        venue: 'Pearl Continental',
      );

      invCtrl.bindToEvent(event);
      expect(invCtrl.selectedEventId.value, event.id);
      expect(invCtrl.venue.value, 'Pearl Continental');
      expect(invCtrl.dateTime.value, contains('24 Dec 2026'));

      invCtrl.intro.value = 'Join the family of';
      invCtrl.name1.value = 'Ali';
      invCtrl.name2.value = 'Ayesha';
      invCtrl.saveToSelectedEvent();

      final savedEvent = eventCtrl.getById(event.id)!;
      expect(savedEvent.invitationDesign, isNotNull);
      expect(savedEvent.invitationDesign!.name1, 'Ali');
      expect(savedEvent.invitationDesign!.name2, 'Ayesha');

      final guest = guestBook.inviteGuest(
        name: 'Bilal Khan',
        partySize: 3,
        eventId: event.id,
        email: 'bilal@example.com',
      );

      final message = InviteShareService.buildInviteMessage(
        event: savedEvent,
        design: eventCtrl.effectiveInvitationDesign(savedEvent),
        guest: guest,
      );

      expect(message, contains('Bilal Khan'));
      expect(message, contains('Wedding'));
      expect(message, contains('Pearl Continental'));
      expect(message, contains('Party Size: 3'));
      expect(message, contains('Email: bilal@example.com'));
      expect(message, contains('Password: ${guest.password}'));
    },
  );

  test(
    'Invited guest logs in with generated credentials, sees only their invited events, and RSVP updates GuestBook',
    () {
      final auth = Get.find<AuthController>();
      final eventCtrl = Get.find<EventController>();
      final guestBook = Get.find<GuestBookController>();
      final guestHome = Get.find<GuestHomeController>();

      final wedding = eventCtrl.createEvent(
        hostName: 'Umer Ali',
        email: 'umer@example.com',
        phone: '+923001234567',
        eventDate: DateTime(2026, 12, 24),
        totalGuests: 50,
        guestsPerTable: 10,
        functionType: 'Wedding',
        venue: 'Royal Hall',
      );
      eventCtrl.addPhotosToEvent(wedding.id, ['/tmp/wedding1.png']);

      final birthday = eventCtrl.createEvent(
        hostName: 'Umer Ali',
        email: 'umer@example.com',
        phone: '+923001234567',
        eventDate: DateTime(2027, 1, 10),
        totalGuests: 25,
        guestsPerTable: 5,
        functionType: 'Birthday',
        venue: 'Garden Lawn',
      );

      final invited = guestBook.inviteGuest(
        name: 'Zara Tariq',
        partySize: 2,
        eventId: wedding.id,
      );

      final loginError = auth.loginGuest(
        email: invited.email,
        password: invited.password,
      );
      expect(loginError, isNull);
      expect(auth.currentGuest?.fullName, 'Zara Tariq');

      final visible = guestHome.invitations;
      expect(visible, hasLength(1));
      expect(visible.first.id, wedding.id);
      expect(visible.first.photoPaths, ['/tmp/wedding1.png']);
      expect(visible.any((e) => e.id == birthday.id), isFalse);

      // Guest RSVPs Going -> updates GuestBookController for that event
      guestHome.updateRsvp(wedding.id, GuestRsvpStatus.going);
      final updatedGuestItem = guestBook.guests.firstWhere(
        (g) => g.id == invited.id,
      );
      expect(updatedGuestItem.status, GuestStatus.accepted);
    },
  );

  testWidgets(
    'HostGuestBookScreen invite flow creates credentials and opens InviteShareSheet with card & WhatsApp actions',
    (tester) async {
      final eventCtrl = Get.find<EventController>();
      final event = eventCtrl.createEvent(
        hostName: 'Umer Ali',
        email: 'umer@example.com',
        phone: '+923001234567',
        eventDate: DateTime(2026, 12, 30),
        totalGuests: 40,
        guestsPerTable: 8,
        functionType: 'Wedding',
        venue: 'Grand Ballroom',
      );

      await tester.pumpWidget(_wrap(HostGuestBookScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Invite guest'));
      await tester.pumpAndSettle();

      expect(find.text('Invite a Guest'), findsOneWidget);
      expect(find.text('Create & Share Invite'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Sarah Jenkins'),
        'Hina Malik',
      );
      await tester.tap(find.text('Create & Share Invite'));
      await tester.pumpAndSettle();

      expect(find.byType(InviteShareSheet), findsOneWidget);
      expect(find.byType(InvitationCard), findsOneWidget);
      expect(find.text('Guest Login Credentials'), findsOneWidget);
      expect(find.text('Email: hina.malik@mehfil.guest'), findsOneWidget);
      expect(find.text('Send on WhatsApp'), findsOneWidget);
      expect(find.text('Share card & details'), findsOneWidget);

      final guestBook = Get.find<GuestBookController>();
      expect(guestBook.guests, hasLength(1));
      expect(guestBook.guests.first.eventId, event.id);
    },
  );

  testWidgets(
    'GuestHomeScreen shows empty state when signed-in guest has no invited events',
    (tester) async {
      final auth = Get.find<AuthController>();
      final eventCtrl = Get.find<EventController>();
      eventCtrl.createEvent(
        hostName: 'Umer Ali',
        email: 'umer@example.com',
        phone: '+923001234567',
        eventDate: DateTime(2026, 12, 30),
        totalGuests: 40,
        guestsPerTable: 8,
        functionType: 'Wedding',
        venue: 'Grand Ballroom',
      );

      final guestUser = auth.registerOrGetGuestAccount(fullName: 'New Guest');
      auth.loginGuest(email: guestUser.email, password: guestUser.password);

      await tester.pumpWidget(_wrap(const GuestHomeScreen()));
      await tester.pumpAndSettle();

      expect(find.text('No invitations yet'), findsOneWidget);
      expect(find.text('View event'), findsNothing);
    },
  );
}
