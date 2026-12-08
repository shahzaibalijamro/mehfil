import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../constants/user_roles.dart';
import '../../../controllers/auth_controller.dart';
import '../../widgets/app_header.dart';

class GuestHeader extends StatelessWidget {
  final String badgeText;
  final String? subtitle;
  final String title;
  final String? initials;
  final Widget? action;
  final Widget? extraContent;
  final bool showBackButton;

  const GuestHeader({
    super.key,
    this.badgeText = 'GUEST PANEL',
    this.subtitle,
    required this.title,
    this.initials,
    this.action,
    this.extraContent,
    this.showBackButton = false,
  });

  @override
  Widget build(BuildContext context) {
    if (initials != null || !Get.isRegistered<AuthController>()) {
      return AppHeader(
        badgeText: badgeText,
        badgeBackgroundColor: const Color(0xFFE7C25D),
        badgeTextColor: const Color(0xFF281703),
        subtitle: subtitle,
        title: title,
        avatarInitials: initials ?? UserRole.guest.initials,
        action: action,
        extraContent: extraContent,
        showBackButton: showBackButton,
        bottomPadding: extraContent != null ? 18 : 24,
        titleMaxLines: 1,
      );
    }

    final authController = Get.find<AuthController>();
    return Obx(
      () => AppHeader(
        badgeText: badgeText,
        badgeBackgroundColor: const Color(0xFFE7C25D),
        badgeTextColor: const Color(0xFF281703),
        subtitle: subtitle,
        title: title,
        avatarInitials: authController.initialsFor(UserRole.guest),
        action: action,
        extraContent: extraContent,
        showBackButton: showBackButton,
        bottomPadding: extraContent != null ? 18 : 24,
        titleMaxLines: 1,
      ),
    );
  }
}
