import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../constants/user_roles.dart';
import '../../../controllers/auth_controller.dart';
import '../../../theme/app_theme.dart';
import '../../widgets/role_header.dart';
import '../widgets/settings_group_card.dart';
import '../widgets/settings_menu_tile.dart';

/// Notification preferences screen backed by in-memory user settings.
class NotificationSettingsScreen extends StatelessWidget {
  final UserRole role;

  const NotificationSettingsScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = context.customColors;
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Column(
        children: [
          RoleHeader(
            role: role,
            subtitle: 'Preferences',
            title: 'Notifications',
            showBackButton: true,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                24,
                20,
                MediaQuery.paddingOf(context).bottom + 28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Stay in the loop',
                    style: GoogleFonts.poppins(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Choose which updates you would like to receive.',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: customColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Obx(() {
                    final user = authController.userForRole(role);
                    final eventReminders = user?.eventReminders ?? true;
                    final invitationUpdates = user?.invitationUpdates ?? true;
                    final guestRsvps = user?.guestRsvps ?? true;
                    final announcements = user?.announcements ?? false;

                    return SettingsGroupCard(
                      children: [
                        SettingsMenuTile(
                          icon: Icons.notifications_active_outlined,
                          title: 'Event reminders',
                          subtitle: 'Reminders about upcoming events',
                          trailing: Switch.adaptive(
                            value: eventReminders,
                            onChanged: (value) =>
                                authController.updateNotifications(
                                  role: role,
                                  eventReminders: value,
                                ),
                          ),
                        ),
                        SettingsMenuTile(
                          icon: Icons.mail_outline_rounded,
                          title: 'Invitation updates',
                          subtitle: 'New invitations and changes',
                          trailing: Switch.adaptive(
                            value: invitationUpdates,
                            onChanged: (value) =>
                                authController.updateNotifications(
                                  role: role,
                                  invitationUpdates: value,
                                ),
                          ),
                        ),
                        SettingsMenuTile(
                          icon: Icons.groups_outlined,
                          title: 'Guest RSVPs',
                          subtitle: 'Responses from your guests',
                          trailing: Switch.adaptive(
                            value: guestRsvps,
                            onChanged: (value) =>
                                authController.updateNotifications(
                                  role: role,
                                  guestRsvps: value,
                                ),
                          ),
                        ),
                        SettingsMenuTile(
                          icon: Icons.campaign_outlined,
                          title: 'Announcements',
                          subtitle: 'Product news and tips',
                          trailing: Switch.adaptive(
                            value: announcements,
                            onChanged: (value) =>
                                authController.updateNotifications(
                                  role: role,
                                  announcements: value,
                                ),
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
