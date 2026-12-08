import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../constants/user_roles.dart';
import '../../../controllers/auth_controller.dart';
import '../../widgets/app_header.dart';

class HostHeader extends StatelessWidget {
  final String badgeText;
  final String? subtitle;
  final String title;
  final String? initials;
  final Widget? action;
  final Widget? extraContent;
  final bool showBackButton;

  const HostHeader({
    super.key,
    this.badgeText = 'HOST PANEL',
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
        subtitle: subtitle,
        title: title,
        avatarInitials: initials ?? UserRole.host.initials,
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
        subtitle: subtitle,
        title: title,
        avatarInitials: authController.initialsFor(UserRole.host),
        action: action,
        extraContent: extraContent,
        showBackButton: showBackButton,
        bottomPadding: extraContent != null ? 18 : 24,
        titleMaxLines: 1,
      ),
    );
  }
}
