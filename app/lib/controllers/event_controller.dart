import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/event_invitation_design.dart';
import 'auth_controller.dart';
import 'guest_book_controller.dart';

class EventActivityItem {
  final String activity;
  final String time;

  const EventActivityItem({required this.activity, required this.time});
}

class AppEvent {
  final String id;
  final String title;
  final String hostName;
  final String email;
  final String phone;
  final String day;
  final String month;
  final String year;
  final DateTime eventDate;
  final String timings;
  final String venue;
  final double? latitude;
  final double? longitude;
  final int totalGuests;
  final int guestsPerTable;
  final int tablesCount;
  final Color badgeBackgroundColor;
  final Color badgeTextColor;
  final Color guestBannerColor;
  final List<EventActivityItem> activities;
  final List<String> photoPaths;
  final EventInvitationDesign? invitationDesign;

  const AppEvent({
    required this.id,
    required this.title,
    required this.hostName,
    required this.email,
    required this.phone,
    required this.day,
    required this.month,
    required this.year,
    required this.eventDate,
    required this.timings,
    required this.venue,
    this.latitude,
    this.longitude,
    required this.totalGuests,
    required this.guestsPerTable,
    required this.tablesCount,
    required this.badgeBackgroundColor,
    required this.badgeTextColor,
    required this.guestBannerColor,
    required this.activities,
    this.photoPaths = const [],
    this.invitationDesign,
  });

  String get formattedFullDate => '$day ${_fullMonthName(month)} $year';

  String get formattedShortDate => '$day ${_titleCaseMonth(month)} $year';

  AppEvent copyWith({
    String? title,
    String? hostName,
    String? email,
    String? phone,
    String? day,
    String? month,
    String? year,
    DateTime? eventDate,
    String? timings,
    String? venue,
    double? latitude,
    double? longitude,
    int? totalGuests,
    int? guestsPerTable,
    int? tablesCount,
    List<EventActivityItem>? activities,
    List<String>? photoPaths,
    EventInvitationDesign? invitationDesign,
  }) {
    return AppEvent(
      id: id,
      title: title ?? this.title,
      hostName: hostName ?? this.hostName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      day: day ?? this.day,
      month: month ?? this.month,
      year: year ?? this.year,
      eventDate: eventDate ?? this.eventDate,
      timings: timings ?? this.timings,
      venue: venue ?? this.venue,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      totalGuests: totalGuests ?? this.totalGuests,
      guestsPerTable: guestsPerTable ?? this.guestsPerTable,
      tablesCount: tablesCount ?? this.tablesCount,
      badgeBackgroundColor: badgeBackgroundColor,
      badgeTextColor: badgeTextColor,
      guestBannerColor: guestBannerColor,
      activities: activities ?? this.activities,
      photoPaths: photoPaths ?? this.photoPaths,
      invitationDesign: invitationDesign ?? this.invitationDesign,
    );
  }

  static String _titleCaseMonth(String shortMonth) {
    final clean = shortMonth.trim();
    if (clean.isEmpty) return 'Jan';
    return clean[0].toUpperCase() + clean.substring(1).toLowerCase();
  }

  static String _fullMonthName(String shortMonth) {
    const names = {
      'JAN': 'January',
      'FEB': 'February',
      'MAR': 'March',
      'APR': 'April',
      'MAY': 'May',
      'JUN': 'June',
      'JUL': 'July',
      'AUG': 'August',
      'SEP': 'September',
      'OCT': 'October',
      'NOV': 'November',
      'DEC': 'December',
    };
    return names[shortMonth.toUpperCase()] ?? _titleCaseMonth(shortMonth);
  }
}

class _EventPalette {
  final Color badgeBg;
  final Color badgeText;
  final Color guestBanner;

  const _EventPalette(this.badgeBg, this.badgeText, this.guestBanner);
}

class EventController extends GetxController {
  final RxList<AppEvent> events = <AppEvent>[].obs;

  static const List<_EventPalette> _palettes = [
    _EventPalette(Color(0xFFEDE4F7), Color(0xFF561A83), Color(0xFFEBD9FA)),
    _EventPalette(Color(0xFFFBEFD6), Color(0xFF561A83), Color(0xFFFAEBBE)),
    _EventPalette(Color(0xFFE0F4E8), Color(0xFF386641), Color(0xFFDDF3E6)),
  ];

  static const List<String> _monthAbbrs = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];

  AppEvent? getById(String id) =>
      events.firstWhereOrNull((event) => event.id == id);

  AppEvent createEvent({
    required String hostName,
    required String email,
    required String phone,
    required DateTime eventDate,
    required int totalGuests,
    required int guestsPerTable,
    required String functionType,
    String? venue,
    double? latitude,
    double? longitude,
  }) {
    final parsedDate = DateTime(
      eventDate.year,
      eventDate.month,
      eventDate.day,
      19,
      0,
    );

    final safeGuests = totalGuests > 0 ? totalGuests : 0;
    final safePerTable = guestsPerTable > 0 ? guestsPerTable : 8;
    final tablesCount = safeGuests > 0 ? (safeGuests / safePerTable).ceil() : 0;

    final palette = _palettes[events.length % _palettes.length];
    final cleanHostName = hostName.trim().isNotEmpty
        ? hostName.trim()
        : (Get.isRegistered<AuthController>()
              ? Get.find<AuthController>().registeredHostName
              : 'Host User');

    final event = AppEvent(
      id: 'evt-${DateTime.now().millisecondsSinceEpoch}',
      title: functionType,
      hostName: cleanHostName,
      email: email.trim(),
      phone: phone.trim(),
      day: parsedDate.day.toString().padLeft(2, '0'),
      month: _monthAbbrs[parsedDate.month - 1],
      year: parsedDate.year.toString(),
      eventDate: parsedDate,
      timings: '7:00 PM – 11:30 PM',
      venue: (venue != null && venue.trim().isNotEmpty)
          ? venue.trim()
          : 'Grand Celebration Hall',
      latitude: latitude,
      longitude: longitude,
      totalGuests: safeGuests,
      guestsPerTable: safePerTable,
      tablesCount: tablesCount,
      badgeBackgroundColor: palette.badgeBg,
      badgeTextColor: palette.badgeText,
      guestBannerColor: palette.guestBanner,
      activities: _defaultActivitiesFor(functionType),
    );

    events.add(event);

    if (tablesCount > 0 && Get.isRegistered<GuestBookController>()) {
      Get.find<GuestBookController>().seedTablesIfEmpty(
        count: tablesCount,
        capacity: safePerTable,
      );
    }

    return event;
  }

  void updateEvent({
    required String id,
    required String eventDateText,
    required String timings,
    required String location,
    required int guests,
    required int tables,
  }) {
    final index = events.indexWhere((e) => e.id == id);
    if (index == -1) return;

    final old = events[index];
    final parsedDate = _parseDateString(eventDateText, fallback: old.eventDate);

    events[index] = old.copyWith(
      day: parsedDate.day.toString().padLeft(2, '0'),
      month: _monthAbbrs[parsedDate.month - 1],
      year: parsedDate.year.toString(),
      eventDate: parsedDate,
      timings: timings.trim().isNotEmpty ? timings.trim() : old.timings,
      venue: location.trim().isNotEmpty ? location.trim() : old.venue,
      totalGuests: guests >= 0 ? guests : old.totalGuests,
      tablesCount: tables >= 0 ? tables : old.tablesCount,
    );
    events.refresh();
  }

  void updateHostNameForEvents(String newHostName) {
    final trimmed = newHostName.trim();
    if (trimmed.isEmpty) return;
    for (int i = 0; i < events.length; i++) {
      events[i] = events[i].copyWith(hostName: trimmed);
    }
    events.refresh();
  }

  /// Appends new unique gallery photo paths to the event and notifies listeners.
  void addPhotosToEvent(String id, List<String> paths) {
    final index = events.indexWhere((e) => e.id == id);
    if (index == -1) return;

    final cleaned = paths
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
    if (cleaned.isEmpty) return;

    final existing = events[index].photoPaths;
    final updated = <String>[...existing];
    for (final path in cleaned) {
      if (!updated.contains(path)) {
        updated.add(path);
      }
    }
    if (updated.length == existing.length) return;

    events[index] = events[index].copyWith(photoPaths: updated);
    events.refresh();
  }

  /// Removes the photo at [photoIndex] from the event immediately.
  void removePhotoFromEvent(String id, int photoIndex) {
    final index = events.indexWhere((e) => e.id == id);
    if (index == -1) return;

    final existing = events[index].photoPaths;
    if (photoIndex < 0 || photoIndex >= existing.length) return;

    final updated = List<String>.from(existing)..removeAt(photoIndex);
    events[index] = events[index].copyWith(photoPaths: updated);
    events.refresh();
  }

  /// Saves a customized invitation card design onto the target event.
  void setEventInvitationDesign(String eventId, EventInvitationDesign design) {
    final index = events.indexWhere((e) => e.id == eventId);
    if (index == -1) return;

    events[index] = events[index].copyWith(invitationDesign: design);
    events.refresh();
  }

  EventInvitationDesign effectiveInvitationDesign(AppEvent event) {
    return event.invitationDesign ??
        EventInvitationDesign.defaultForEvent(
          title: event.title,
          hostName: event.hostName,
          dateTime: '${event.formattedShortDate} · ${event.timings}',
          venue: event.venue,
        );
  }

  DateTime _parseDateString(String raw, {required DateTime fallback}) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return fallback;

    final parts = trimmed
        .split(RegExp(r'[\s/\-,]+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length < 3) return fallback;

    final day = int.tryParse(parts[0]);
    final month = _parseMonthNumber(parts[1]);
    final yearRaw = int.tryParse(parts[2]);

    if (day == null || month == null || yearRaw == null) {
      return fallback;
    }
    final year = yearRaw < 100 ? 2000 + yearRaw : yearRaw;
    return _safeDate(year, month, day.clamp(1, 31));
  }

  int? _parseMonthNumber(String raw) {
    final trimmed = raw.trim();
    final numeric = int.tryParse(trimmed);
    if (numeric != null && numeric >= 1 && numeric <= 12) {
      return numeric;
    }
    final lower = trimmed.toLowerCase();
    for (int i = 0; i < _monthAbbrs.length; i++) {
      if (lower.startsWith(_monthAbbrs[i].toLowerCase())) {
        return i + 1;
      }
    }
    return null;
  }

  DateTime _safeDate(int year, int month, int day) {
    final maxDays = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, day.clamp(1, maxDays), 19, 0);
  }

  List<EventActivityItem> _defaultActivitiesFor(String functionType) {
    switch (functionType) {
      case 'Wedding':
        return const [
          EventActivityItem(activity: 'Guest Arrival & Welcome', time: '7:00 PM'),
          EventActivityItem(activity: 'Nikah / Ceremony & Dinner', time: '8:30 PM'),
        ];
      case 'Birthday':
        return const [
          EventActivityItem(activity: 'Welcome & Games', time: '6:00 PM'),
          EventActivityItem(activity: 'Cake Cutting & Dinner', time: '8:00 PM'),
        ];
      default:
        return [
          EventActivityItem(
            activity: '$functionType Opening Reception',
            time: '7:00 PM',
          ),
          const EventActivityItem(
            activity: 'Main Program & Dinner',
            time: '8:30 PM',
          ),
        ];
    }
  }
}
