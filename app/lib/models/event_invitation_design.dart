import 'package:flutter/material.dart';

/// Saved visual configuration and copy for an event's invitation card.
class EventInvitationDesign {
  final String templateName;
  final Color bgColor;
  final Color textColor;
  final String fontFamily;
  final String intro;
  final String name1;
  final String name2;
  final String dateTime;
  final String venue;
  final bool showDetails;

  const EventInvitationDesign({
    required this.templateName,
    required this.bgColor,
    required this.textColor,
    required this.fontFamily,
    required this.intro,
    required this.name1,
    this.name2 = '',
    required this.dateTime,
    required this.venue,
    this.showDetails = true,
  });

  factory EventInvitationDesign.defaultForEvent({
    required String title,
    required String hostName,
    required String dateTime,
    required String venue,
    Color bgColor = const Color(0xFFFBF6EE),
  }) {
    final cleanHost = hostName.trim().isNotEmpty ? hostName.trim() : 'Mehfil Host';
    final cleanTitle = title.trim().isNotEmpty ? title.trim() : 'Celebration';

    return EventInvitationDesign(
      templateName: 'Classic Event Card',
      bgColor: bgColor,
      textColor: const Color(0xFF2D0F4E),
      fontFamily: 'Great Vibes',
      intro: '$cleanHost invites you to celebrate',
      name1: cleanTitle,
      name2: '',
      dateTime: dateTime,
      venue: venue,
      showDetails: true,
    );
  }

  static Color parseHexColor(String? hex, Color fallback) {
    if (hex == null || hex.trim().isEmpty) return fallback;
    final clean = hex.trim().replaceFirst('#', '');
    if (clean.length == 6) {
      final val = int.tryParse('FF$clean', radix: 16);
      if (val != null) return Color(val);
    } else if (clean.length == 8) {
      final val = int.tryParse(clean, radix: 16);
      if (val != null) return Color(val);
    }
    return fallback;
  }

  static String toHexColor(Color color) {
    final hex = color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
    return '#${hex.substring(2)}';
  }

  factory EventInvitationDesign.fromJson(Map<String, dynamic> json) {
    return EventInvitationDesign(
      templateName: (json['templateName'] ?? 'Classic Event Card').toString(),
      bgColor: parseHexColor(
        json['bgColor'] as String?,
        const Color(0xFFFBF6EE),
      ),
      textColor: parseHexColor(
        json['textColor'] as String?,
        const Color(0xFF2D0F4E),
      ),
      fontFamily: (json['fontFamily'] ?? 'Great Vibes').toString(),
      intro: (json['intro'] ?? '').toString(),
      name1: (json['name1'] ?? '').toString(),
      name2: (json['name2'] ?? '').toString(),
      dateTime: (json['dateTime'] ?? '').toString(),
      venue: (json['venue'] ?? '').toString(),
      showDetails: json['showDetails'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'templateName': templateName,
    'bgColor': toHexColor(bgColor),
    'textColor': toHexColor(textColor),
    'fontFamily': fontFamily,
    'intro': intro,
    'name1': name1,
    'name2': name2,
    'dateTime': dateTime,
    'venue': venue,
    'showDetails': showDetails,
  };

  EventInvitationDesign copyWith({
    String? templateName,
    Color? bgColor,
    Color? textColor,
    String? fontFamily,
    String? intro,
    String? name1,
    String? name2,
    String? dateTime,
    String? venue,
    bool? showDetails,
  }) {
    return EventInvitationDesign(
      templateName: templateName ?? this.templateName,
      bgColor: bgColor ?? this.bgColor,
      textColor: textColor ?? this.textColor,
      fontFamily: fontFamily ?? this.fontFamily,
      intro: intro ?? this.intro,
      name1: name1 ?? this.name1,
      name2: name2 ?? this.name2,
      dateTime: dateTime ?? this.dateTime,
      venue: venue ?? this.venue,
      showDetails: showDetails ?? this.showDetails,
    );
  }
}
