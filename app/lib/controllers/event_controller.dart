import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../constants/apis.dart';
import '../models/event_invitation_design.dart';
import '../services/api_client.dart';
import '../services/cloudinary_upload_service.dart';
import 'guest_book_controller.dart';

class EventActivityItem {
  final String id;
  final String activity;
  final String time;

  const EventActivityItem({
    this.id = '',
    required this.activity,
    required this.time,
  });

  factory EventActivityItem.fromJson(Map<String, dynamic> json) {
    return EventActivityItem(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      activity: (json['activity'] ?? '').toString(),
      time: (json['time'] ?? '').toString(),
    );
  }
}

class EventPhotoItem {
  final String id;
  final String url;
  final String publicId;

  const EventPhotoItem({
    required this.id,
    required this.url,
    required this.publicId,
  });

  factory EventPhotoItem.fromJson(Map<String, dynamic> json) {
    return EventPhotoItem(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      url: (json['url'] ?? '').toString(),
      publicId: (json['publicId'] ?? '').toString(),
    );
  }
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
  final List<EventPhotoItem> photos;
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
    this.photos = const [],
    this.invitationDesign,
  });

  List<String> get photoPaths => photos.map((p) => p.url).toList();

  String get formattedFullDate => '$day ${_fullMonthName(month)} $year';

  String get formattedShortDate => '$day ${_titleCaseMonth(month)} $year';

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

  factory AppEvent.fromJson(Map<String, dynamic> json) {
    final rawDate = (json['eventDate'] ?? '').toString();
    final parsedDate = DateTime.tryParse(rawDate)?.toLocal() ?? DateTime.now();

    final rawActivities = json['activities'];
    final activities = rawActivities is List
        ? rawActivities
              .whereType<Map<String, dynamic>>()
              .map(EventActivityItem.fromJson)
              .toList()
        : <EventActivityItem>[];

    final rawPhotos = json['photos'];
    final photos = rawPhotos is List
        ? rawPhotos
              .whereType<Map<String, dynamic>>()
              .map(EventPhotoItem.fromJson)
              .toList()
        : <EventPhotoItem>[];

    final rawDesign = json['invitationDesign'];
    final invitationDesign = rawDesign is Map<String, dynamic>
        ? EventInvitationDesign.fromJson(rawDesign)
        : null;

    return AppEvent(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      hostName: (json['hostName'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      day: parsedDate.day.toString().padLeft(2, '0'),
      month: _monthAbbrs[(parsedDate.month - 1).clamp(0, 11)],
      year: parsedDate.year.toString(),
      eventDate: parsedDate,
      timings: (json['timings'] ?? '7:00 PM – 11:30 PM').toString(),
      venue: (json['venue'] ?? 'Grand Celebration Hall').toString(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      totalGuests: (json['totalGuests'] as num?)?.toInt() ?? 0,
      guestsPerTable: (json['guestsPerTable'] as num?)?.toInt() ?? 8,
      tablesCount: (json['tablesCount'] as num?)?.toInt() ?? 0,
      badgeBackgroundColor: EventInvitationDesign.parseHexColor(
        json['badgeBackgroundColor'] as String?,
        const Color(0xFFEDE4F7),
      ),
      badgeTextColor: EventInvitationDesign.parseHexColor(
        json['badgeTextColor'] as String?,
        const Color(0xFF561A83),
      ),
      guestBannerColor: EventInvitationDesign.parseHexColor(
        json['guestBannerColor'] as String?,
        const Color(0xFFEBD9FA),
      ),
      activities: activities,
      photos: photos,
      invitationDesign: invitationDesign,
    );
  }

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
    List<EventPhotoItem>? photos,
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
      photos: photos ?? this.photos,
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

class EventController extends GetxController {
  final RxList<AppEvent> events = <AppEvent>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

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

  void clearAll() {
    events.clear();
    errorMessage.value = null;
    isLoading.value = false;
  }

  void _upsertEvent(AppEvent updated) {
    final index = events.indexWhere((e) => e.id == updated.id);
    if (index == -1) {
      events.add(updated);
    } else {
      events[index] = updated;
    }
    events.refresh();
  }

  Future<void> fetchEvents() async {
    if (!ApiClient.instance.hasTokens) return;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final res = await ApiClient.instance.get(APIENDPOINTS.events);
      final data = res['data'] as Map<String, dynamic>?;
      final rawList = data?['events'] as List<dynamic>? ?? const [];
      final loaded = rawList
          .whereType<Map<String, dynamic>>()
          .map(AppEvent.fromJson)
          .toList();
      events.assignAll(loaded);
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unable to load events.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<AppEvent?> createEvent({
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
  }) async {
    final parsedDate = DateTime(
      eventDate.year,
      eventDate.month,
      eventDate.day,
      19,
      0,
    );

    final res = await ApiClient.instance.post(
      APIENDPOINTS.events,
      body: {
        'title': functionType,
        'hostName': hostName.trim(),
        if (email.trim().isNotEmpty) 'email': email.trim(),
        'phone': phone.trim(),
        'eventDate': parsedDate.toUtc().toIso8601String(),
        'totalGuests': totalGuests > 0 ? totalGuests : 0,
        'guestsPerTable': guestsPerTable > 0 ? guestsPerTable : 8,
        if (venue != null && venue.trim().isNotEmpty) 'venue': venue.trim(),
        'latitude': ?latitude,
        'longitude': ?longitude,
      },
    );

    final data = res['data'] as Map<String, dynamic>?;
    final eventJson = data?['event'] as Map<String, dynamic>?;
    if (eventJson == null) return null;

    final created = AppEvent.fromJson(eventJson);
    _upsertEvent(created);

    if (Get.isRegistered<GuestBookController>()) {
      await Get.find<GuestBookController>().loadForEvent(created.id);
    }

    return created;
  }

  Future<String?> updateEvent({
    required String id,
    required String eventDateText,
    required String timings,
    required String location,
    required int guests,
    required int tables,
  }) async {
    final old = getById(id);
    if (old == null) return 'Event not found.';

    final parsedDate = _parseDateString(eventDateText, fallback: old.eventDate);

    try {
      final res = await ApiClient.instance.patch(
        APIENDPOINTS.eventById(id),
        body: {
          'eventDate': parsedDate.toUtc().toIso8601String(),
          if (timings.trim().isNotEmpty) 'timings': timings.trim(),
          if (location.trim().isNotEmpty) 'venue': location.trim(),
          'totalGuests': guests >= 0 ? guests : old.totalGuests,
          'tablesCount': tables >= 0 ? tables : old.tablesCount,
        },
      );
      final data = res['data'] as Map<String, dynamic>?;
      final eventJson = data?['event'] as Map<String, dynamic>?;
      if (eventJson != null) {
        _upsertEvent(AppEvent.fromJson(eventJson));
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not update event.';
    }
  }

  Future<String?> deleteEvent(String id) async {
    try {
      await ApiClient.instance.delete(APIENDPOINTS.eventById(id));
      events.removeWhere((e) => e.id == id);
      events.refresh();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not delete event.';
    }
  }

  Future<String?> addActivity(
    String eventId, {
    required String activity,
    required String time,
  }) async {
    try {
      final res = await ApiClient.instance.post(
        APIENDPOINTS.eventActivities(eventId),
        body: {'activity': activity.trim(), 'time': time.trim()},
      );
      final data = res['data'] as Map<String, dynamic>?;
      final eventJson = data?['event'] as Map<String, dynamic>?;
      if (eventJson != null) {
        _upsertEvent(AppEvent.fromJson(eventJson));
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not add activity.';
    }
  }

  Future<String?> updateActivity(
    String eventId,
    String activityId, {
    required String activity,
    required String time,
  }) async {
    try {
      final res = await ApiClient.instance.patch(
        APIENDPOINTS.eventActivityById(eventId, activityId),
        body: {'activity': activity.trim(), 'time': time.trim()},
      );
      final data = res['data'] as Map<String, dynamic>?;
      final eventJson = data?['event'] as Map<String, dynamic>?;
      if (eventJson != null) {
        _upsertEvent(AppEvent.fromJson(eventJson));
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not update activity.';
    }
  }

  Future<String?> deleteActivity(String eventId, String activityId) async {
    try {
      final res = await ApiClient.instance.delete(
        APIENDPOINTS.eventActivityById(eventId, activityId),
      );
      final data = res['data'] as Map<String, dynamic>?;
      final eventJson = data?['event'] as Map<String, dynamic>?;
      if (eventJson != null) {
        _upsertEvent(AppEvent.fromJson(eventJson));
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not delete activity.';
    }
  }

  void updateHostNameForEvents(String newHostName) {
    final trimmed = newHostName.trim();
    if (trimmed.isEmpty) return;
    for (int i = 0; i < events.length; i++) {
      events[i] = events[i].copyWith(hostName: trimmed);
    }
    events.refresh();
  }

  Future<int> uploadAndAddPhotos(String eventId, List<XFile> files) async {
    if (files.isEmpty) return 0;

    final uploaded = <CloudinaryUploadedAsset>[];
    for (final file in files) {
      final asset = await CloudinaryUploadService.uploadImage(
        file: file,
        purpose: 'event_photo',
        eventId: eventId,
      );
      uploaded.add(asset);
    }

    final previousCount = getById(eventId)?.photos.length ?? 0;

    final res = await ApiClient.instance.post(
      APIENDPOINTS.eventPhotos(eventId),
      body: {'photos': uploaded.map((a) => a.toJson()).toList()},
    );

    final data = res['data'] as Map<String, dynamic>?;
    final eventJson = data?['event'] as Map<String, dynamic>?;
    if (eventJson != null) {
      final updated = AppEvent.fromJson(eventJson);
      _upsertEvent(updated);
      return (updated.photos.length - previousCount).clamp(0, uploaded.length);
    }
    return uploaded.length;
  }

  Future<String?> removePhotoFromEvent(String eventId, int photoIndex) async {
    final existing = getById(eventId);
    if (existing == null ||
        photoIndex < 0 ||
        photoIndex >= existing.photos.length) {
      return 'Photo not found.';
    }
    final photoId = existing.photos[photoIndex].id;
    try {
      final res = await ApiClient.instance.delete(
        APIENDPOINTS.eventPhotoById(eventId, photoId),
      );
      final data = res['data'] as Map<String, dynamic>?;
      final eventJson = data?['event'] as Map<String, dynamic>?;
      if (eventJson != null) {
        _upsertEvent(AppEvent.fromJson(eventJson));
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not remove photo.';
    }
  }

  Future<String?> setEventInvitationDesign(
    String eventId,
    EventInvitationDesign design,
  ) async {
    try {
      final res = await ApiClient.instance.put(
        APIENDPOINTS.eventInvitation(eventId),
        body: design.toJson(),
      );
      final data = res['data'] as Map<String, dynamic>?;
      final eventJson = data?['event'] as Map<String, dynamic>?;
      if (eventJson != null) {
        _upsertEvent(AppEvent.fromJson(eventJson));
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not save invitation design.';
    }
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
}
