import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/apis.dart';
import '../constants/user_roles.dart';
import '../models/event_invitation_design.dart';
import '../services/api_client.dart';
import 'auth_controller.dart';
import 'event_controller.dart';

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
  final int partySize;
  final String? assignedTableName;
  final String? assignedTableShape;
  final EventInvitationDesign? invitationDesign;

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
    this.partySize = 1,
    this.assignedTableName,
    this.assignedTableShape,
    this.invitationDesign,
  });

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

  static const List<String> _fullMonthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  factory GuestInvitationItem.fromJson(Map<String, dynamic> json) {
    final rawDate = (json['eventDate'] ?? '').toString();
    final eventDate = DateTime.tryParse(rawDate)?.toLocal() ?? DateTime.now();
    final day = eventDate.day.toString().padLeft(2, '0');
    final month = _monthAbbrs[(eventDate.month - 1).clamp(0, 11)];
    final fullMonth = _fullMonthNames[(eventDate.month - 1).clamp(0, 11)];

    final rawActivities = json['activities'];
    final activities = rawActivities is List
        ? rawActivities
              .whereType<Map<String, dynamic>>()
              .map(EventActivityItem.fromJson)
              .toList()
        : <EventActivityItem>[];

    final rawPhotos = json['photos'];
    final photoPaths = rawPhotos is List
        ? rawPhotos
              .whereType<Map<String, dynamic>>()
              .map((p) => (p['url'] ?? '').toString())
              .where((u) => u.isNotEmpty)
              .toList()
        : <String>[];

    final rawRsvp = (json['rsvpStatus'] ?? 'pending').toString().toLowerCase();
    final rsvpStatus = switch (rawRsvp) {
      'going' => GuestRsvpStatus.going,
      'declined' => GuestRsvpStatus.declined,
      _ => GuestRsvpStatus.pending,
    };

    final assignedTable = json['assignedTable'];
    String? tableName;
    String? tableShape;
    if (assignedTable is Map<String, dynamic>) {
      tableName = assignedTable['name'] as String?;
      tableShape = assignedTable['shape'] as String?;
    }

    final rawDesign = json['invitationDesign'];
    final design = rawDesign is Map<String, dynamic>
        ? EventInvitationDesign.fromJson(rawDesign)
        : null;

    return GuestInvitationItem(
      id: (json['eventId'] ?? json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      hostName: (json['hostName'] ?? 'Mehfil Host').toString(),
      venue: (json['venue'] ?? 'Venue TBA').toString(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      day: day,
      month: month,
      fullDate: '$day $fullMonth ${eventDate.year}',
      timings: (json['timings'] ?? '7:00 PM – 11:30 PM').toString(),
      eventDate: eventDate,
      activities: activities,
      photoPaths: photoPaths,
      bannerColor: EventInvitationDesign.parseHexColor(
        json['guestBannerColor'] as String?,
        const Color(0xFFEBD9FA),
      ),
      dateTextColor: EventInvitationDesign.parseHexColor(
        json['badgeTextColor'] as String?,
        const Color(0xFF561A83),
      ),
      rsvpStatus: rsvpStatus,
      partySize: (json['partySize'] as num?)?.toInt() ?? 1,
      assignedTableName: tableName,
      assignedTableShape: tableShape,
      invitationDesign: design,
    );
  }

  GuestInvitationItem copyWith({
    GuestRsvpStatus? rsvpStatus,
    List<String>? photoPaths,
    String? assignedTableName,
    String? assignedTableShape,
    bool clearAssignedTable = false,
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
      partySize: partySize,
      assignedTableName: clearAssignedTable
          ? null
          : (assignedTableName ?? this.assignedTableName),
      assignedTableShape: clearAssignedTable
          ? null
          : (assignedTableShape ?? this.assignedTableShape),
      invitationDesign: invitationDesign,
    );
  }
}

class GuestHomeController extends GetxController {
  final RxList<GuestInvitationItem> invitations = <GuestInvitationItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  String get guestName {
    if (Get.isRegistered<AuthController>()) {
      return Get.find<AuthController>().displayNameFor(UserRole.guest);
    }
    return UserRole.guest.displayName;
  }

  void clearAll() {
    invitations.clear();
    errorMessage.value = null;
    isLoading.value = false;
  }

  Future<void> fetchInvitations() async {
    if (!ApiClient.instance.hasTokens) return;
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final res = await ApiClient.instance.get(APIENDPOINTS.guestInvitations);
      final data = res['data'] as Map<String, dynamic>?;
      final rawList = data?['invitations'] as List<dynamic>? ?? const [];
      final loaded = rawList
          .whereType<Map<String, dynamic>>()
          .map(GuestInvitationItem.fromJson)
          .toList();
      invitations.assignAll(loaded);
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unable to load invitations.';
    } finally {
      isLoading.value = false;
    }
  }

  GuestInvitationItem? getById(String id) =>
      invitations.firstWhereOrNull((item) => item.id == id);

  Future<String?> updateRsvp(String id, GuestRsvpStatus status) async {
    final index = invitations.indexWhere((i) => i.id == id);
    final previous = index != -1 ? invitations[index] : null;

    if (index != -1) {
      invitations[index] = invitations[index].copyWith(
        rsvpStatus: status,
        clearAssignedTable: status != GuestRsvpStatus.going,
      );
      invitations.refresh();
    }

    final statusString = switch (status) {
      GuestRsvpStatus.going => 'going',
      GuestRsvpStatus.declined => 'declined',
      GuestRsvpStatus.pending => 'pending',
    };

    try {
      final res = await ApiClient.instance.patch(
        APIENDPOINTS.guestInvitationRsvp(id),
        body: {'rsvpStatus': statusString},
      );
      final data = res['data'] as Map<String, dynamic>?;
      final invJson = data?['invitation'] as Map<String, dynamic>?;
      if (invJson != null && index != -1) {
        invitations[index] = GuestInvitationItem.fromJson(invJson);
        invitations.refresh();
      }
      return null;
    } on ApiException catch (e) {
      if (previous != null && index != -1) {
        invitations[index] = previous;
        invitations.refresh();
      }
      return e.message;
    } catch (_) {
      if (previous != null && index != -1) {
        invitations[index] = previous;
        invitations.refresh();
      }
      return 'Could not update RSVP.';
    }
  }
}
