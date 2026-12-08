import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/user_roles.dart';
import '../views/host/guest-book/widgets/guest_list_card.dart';
import 'auth_controller.dart';
import 'event_controller.dart';
import 'guest_book_controller.dart';

enum GuestRsvpStatus { pending, going, declined }

class GuestInvitationItem {
  final String id;
  final String title;
  final String hostName;
  final String venue;
  final double? latitude;
  final double? longitude;
  final String day;
  final String month;
  final String fullDate;
  final String timings;
  final DateTime eventDate;
  final List<EventActivityItem> activities;
  final List<String> photoPaths;
  final Color bannerColor;
  final Color dateTextColor;
  final GuestRsvpStatus rsvpStatus;

  const GuestInvitationItem({
    required this.id,
    required this.title,
    required this.hostName,
    required this.venue,
    this.latitude,
    this.longitude,
    required this.day,
    required this.month,
    required this.fullDate,
    required this.timings,
    required this.eventDate,
    this.activities = const [],
    this.photoPaths = const [],
    required this.bannerColor,
    required this.dateTextColor,
    this.rsvpStatus = GuestRsvpStatus.pending,
  });

  GuestInvitationItem copyWith({
    GuestRsvpStatus? rsvpStatus,
    List<String>? photoPaths,
  }) {
    return GuestInvitationItem(
      id: id,
      title: title,
      hostName: hostName,
      venue: venue,
      latitude: latitude,
      longitude: longitude,
      day: day,
      month: month,
      fullDate: fullDate,
      timings: timings,
      eventDate: eventDate,
      activities: activities,
      photoPaths: photoPaths ?? this.photoPaths,
      bannerColor: bannerColor,
      dateTextColor: dateTextColor,
      rsvpStatus: rsvpStatus ?? this.rsvpStatus,
    );
  }
}

class GuestHomeController extends GetxController {
  final RxMap<String, GuestRsvpStatus> _rsvpStatuses =
      <String, GuestRsvpStatus>{}.obs;

  String get guestName {
    if (Get.isRegistered<AuthController>()) {
      return Get.find<AuthController>().displayNameFor(UserRole.guest);
    }
    return UserRole.guest.displayName;
  }

  List<GuestInvitationItem> get invitations {
    final hostDisplayName = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>().registeredHostName
        : 'Mehfil Host';

    final createdEvents = Get.isRegistered<EventController>()
        ? Get.find<EventController>().events
        : <AppEvent>[];

    if (createdEvents.isNotEmpty) {
      final currentGuest = Get.isRegistered<AuthController>()
          ? Get.find<AuthController>().currentGuest
          : null;

      Iterable<AppEvent> visibleEvents = createdEvents;
      if (currentGuest != null && Get.isRegistered<GuestBookController>()) {
        final invitedIds = Get.find<GuestBookController>()
            .invitedEventIdsForGuest(currentGuest.id);
        // Invited guest accounts only see events they were invited to.
        // The built-in demo guest ('guest-1') keeps access to all events
        // when no explicit invites have been sent to it yet.
        if (currentGuest.id != 'guest-1' || invitedIds.isNotEmpty) {
          visibleEvents = createdEvents.where(
            (e) => invitedIds.contains(e.id),
          );
        }
      }

      return visibleEvents.map((event) {
        return GuestInvitationItem(
          id: event.id,
          title: event.title,
          hostName: event.hostName.isNotEmpty ? event.hostName : hostDisplayName,
          venue: event.venue,
          latitude: event.latitude,
          longitude: event.longitude,
          day: event.day,
          month: event.month,
          fullDate: event.formattedFullDate,
          timings: event.timings,
          eventDate: event.eventDate,
          activities: event.activities,
          photoPaths: event.photoPaths,
          bannerColor: event.guestBannerColor,
          dateTextColor: const Color(0xFF561A83),
          rsvpStatus: _rsvpStatuses[event.id] ?? GuestRsvpStatus.pending,
        );
      }).toList();
    }

    return [
      GuestInvitationItem(
        id: 'inv-1',
        title: 'Wedding',
        hostName: hostDisplayName,
        venue: 'Grand Plaza Hotel & Resorts',
        day: '12',
        month: 'DEC',
        fullDate: '12 December 2026',
        timings: '7:00 PM – 11:30 PM',
        eventDate: DateTime(2026, 12, 12, 19, 0),
        activities: const [
          EventActivityItem(activity: 'Guest Arrival & Welcome', time: '7:00 PM'),
          EventActivityItem(activity: 'Nikah / Ceremony & Dinner', time: '8:30 PM'),
        ],
        bannerColor: const Color(0xFFEBD9FA),
        dateTextColor: const Color(0xFF561A83),
        rsvpStatus: _rsvpStatuses['inv-1'] ?? GuestRsvpStatus.pending,
      ),
      GuestInvitationItem(
        id: 'inv-2',
        title: 'Birthday',
        hostName: hostDisplayName,
        venue: 'Pearl Continental Ballroom',
        day: '03',
        month: 'JAN',
        fullDate: '03 January 2027',
        timings: '6:00 PM – 10:00 PM',
        eventDate: DateTime(2027, 1, 3, 18, 0),
        activities: const [
          EventActivityItem(activity: 'Welcome & Games', time: '6:00 PM'),
          EventActivityItem(activity: 'Cake Cutting & Dinner', time: '8:00 PM'),
        ],
        bannerColor: const Color(0xFFFAEBBE),
        dateTextColor: const Color(0xFF561A83),
        rsvpStatus: _rsvpStatuses['inv-2'] ?? GuestRsvpStatus.pending,
      ),
    ];
  }

  GuestInvitationItem? getById(String id) =>
      invitations.firstWhereOrNull((item) => item.id == id);

  void updateRsvp(String id, GuestRsvpStatus status) {
    _rsvpStatuses[id] = status;
    _rsvpStatuses.refresh();

    if (Get.isRegistered<GuestBookController>()) {
      final auth = Get.isRegistered<AuthController>()
          ? Get.find<AuthController>()
          : null;
      final currentGuest = auth?.currentGuest;
      final guestId = currentGuest?.id ?? 'guest-user';
      final guestDisplayName =
          currentGuest?.fullName ?? guestName;

      final mappedStatus = switch (status) {
        GuestRsvpStatus.going => GuestStatus.accepted,
        GuestRsvpStatus.declined => GuestStatus.cancelled,
        GuestRsvpStatus.pending => GuestStatus.pending,
      };

      Get.find<GuestBookController>().syncGuestRsvp(
        guestId: guestId,
        guestName: guestDisplayName,
        eventId: id,
        status: mappedStatus,
      );
    }
  }
}
