import 'package:flutter/material.dart';

import '../../constants/user_roles.dart';
import '../guest/widgets/guest_header.dart';
import '../host/widgets/host_header.dart';

/// Picks the correct role-branded header for shared screens.
class RoleHeader extends StatelessWidget {
  final UserRole role;
  final String? subtitle;
  final String title;
  final bool showBackButton;
  final Widget? action;
  final Widget? extraContent;

  const RoleHeader({
    super.key,
    required this.role,
    this.subtitle,
    required this.title,
    this.showBackButton = false,
    this.action,
    this.extraContent,
  });

  @override
  Widget build(BuildContext context) {
    if (role.isHost) {
      return HostHeader(
        subtitle: subtitle,
        title: title,
        showBackButton: showBackButton,
        action: action,
        extraContent: extraContent,
      );
    }

    return GuestHeader(
      subtitle: subtitle,
      title: title,
      showBackButton: showBackButton,
      action: action,
      extraContent: extraContent,
    );
  }
}
