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
