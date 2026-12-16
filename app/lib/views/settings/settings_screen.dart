import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constants/app_endpoints.dart';
import '../../constants/user_roles.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/theme_controller.dart';
import '../widgets/role_header.dart';
import 'widgets/profile_summary_card.dart';
import 'widgets/settings_group_card.dart';
import 'widgets/settings_menu_tile.dart';

/// Settings tab shared by the Host and Guest panels.
///
/// Shows a profile summary plus account options; profile editing lives on a
/// separate screen, opened from the "Manage profile" row.
class SettingsScreen extends StatelessWidget {
  final UserRole role;

  const SettingsScreen({super.key, required this.role});

  void _open(String route) {
    Get.toNamed(route, arguments: role);
  }

  void _confirmLogout(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              if (Get.isRegistered<AuthController>()) {
                await Get.find<AuthController>().logout(role);
              }
              Get.offAllNamed(
                role.isHost
                    ? AppEndpoints.hostLogin
                    : AppEndpoints.guestSignin,
              );
            },
            child: Text('Log out', style: TextStyle(color: errorColor)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return SafeArea(
      top: false,
      child: Column(
        children: [
          RoleHeader(
            role: role,
            subtitle: 'Preferences',
            title: 'Settings',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProfileSummaryCard(
                    role: role,
                    onTap: () => _open(AppEndpoints.settingsProfile),
                  ),
                  const SizedBox(height: 18),
                  SettingsGroupCard(
                    children: [
                      SettingsMenuTile(
                        icon: Icons.person_outline_rounded,
                        title: 'Manage profile',
                        subtitle: 'Name, email and personal details',
                        onTap: () => _open(AppEndpoints.settingsProfile),
                      ),
                      SettingsMenuTile(
                        icon: Icons.notifications_none_rounded,
                        title: 'Notifications',
                        subtitle: 'Choose what updates you receive',
                        onTap: () => _open(AppEndpoints.settingsNotifications),
                      ),
                      SettingsMenuTile(
                        icon: Icons.lock_outline_rounded,
                        title: 'Change password',
                        subtitle: 'Update your account password',
                        onTap: () => _open(AppEndpoints.settingsPassword),
                      ),
                      SettingsMenuTile(
                        icon: Icons.dark_mode_outlined,
                        title: 'Dark mode',
                        subtitle: 'Use the darker color theme',
                        trailing: Obx(
                          () => Switch.adaptive(
                            value: themeController.isDarkMode,
                            onChanged: (_) => themeController.toggleTheme(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SettingsGroupCard(
                    children: [
                      SettingsMenuTile(
                        icon: Icons.logout_rounded,
                        title: 'Log out',
                        isDestructive: true,
                        onTap: () => _confirmLogout(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
