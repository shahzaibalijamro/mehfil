import 'package:flutter/material.dart';

import '../../widgets/app_header.dart';

class GuestHeader extends StatelessWidget {
  final String badgeText;
  final String? subtitle;
  final String title;
  final String initials;
  final Widget? action;
  final Widget? extraContent;
  final bool showBackButton;

  const GuestHeader({
    super.key,
    this.badgeText = 'GUEST PANEL',
    this.subtitle,
    required this.title,
    this.initials = 'GU',
    this.action,
    this.extraContent,
    this.showBackButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppHeader(
      badgeText: badgeText,
      badgeBackgroundColor: const Color(0xFFE7C25D),
      badgeTextColor: const Color(0xFF281703),
      subtitle: subtitle,
      title: title,
      avatarInitials: initials,
      action: action,
      extraContent: extraContent,
      showBackButton: showBackButton,
      bottomPadding: extraContent != null ? 18 : 24,
      titleMaxLines: 1,
    );
  }
}
