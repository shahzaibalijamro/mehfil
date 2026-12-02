import 'package:flutter/material.dart';

import '../../widgets/app_header.dart';

class HostHeader extends StatelessWidget {
  final String badgeText;
  final String? subtitle;
  final String title;
  final String initials;
  final Widget? action;
  final Widget? extraContent;
  final bool showBackButton;

  const HostHeader({
    super.key,
    this.badgeText = 'HOST PANEL',
    this.subtitle,
    required this.title,
    this.initials = 'HU',
    this.action,
    this.extraContent,
    this.showBackButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppHeader(
      badgeText: badgeText,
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
