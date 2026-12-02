import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../constants/user_roles.dart';
import '../../../theme/app_theme.dart';
import '../../widgets/role_header.dart';
import '../widgets/settings_group_card.dart';
import '../widgets/settings_menu_tile.dart';

/// UI-only notification preferences screen.
class NotificationSettingsScreen extends StatefulWidget {
  final UserRole role;

  const NotificationSettingsScreen({super.key, required this.role});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  // TODO: Persist these preferences when the backend is connected.
  bool _eventReminders = true;
  bool _invitationUpdates = true;
  bool _guestRsvps = true;
  bool _announcements = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = context.customColors;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Column(
        children: [
          RoleHeader(
            role: widget.role,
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
                  SettingsGroupCard(
                    children: [
                      SettingsMenuTile(
                        icon: Icons.notifications_active_outlined,
                        title: 'Event reminders',
                        subtitle: 'Reminders about upcoming events',
                        trailing: Switch.adaptive(
                          value: _eventReminders,
                          onChanged: (value) {
                            setState(() => _eventReminders = value);
                          },
                        ),
                      ),
                      SettingsMenuTile(
                        icon: Icons.mail_outline_rounded,
                        title: 'Invitation updates',
                        subtitle: 'New invitations and changes',
                        trailing: Switch.adaptive(
                          value: _invitationUpdates,
                          onChanged: (value) {
                            setState(() => _invitationUpdates = value);
                          },
                        ),
                      ),
                      SettingsMenuTile(
                        icon: Icons.groups_outlined,
                        title: 'Guest RSVPs',
                        subtitle: 'Responses from your guests',
                        trailing: Switch.adaptive(
                          value: _guestRsvps,
                          onChanged: (value) {
                            setState(() => _guestRsvps = value);
                          },
                        ),
                      ),
                      SettingsMenuTile(
                        icon: Icons.campaign_outlined,
                        title: 'Announcements',
                        subtitle: 'Product news and tips',
                        trailing: Switch.adaptive(
                          value: _announcements,
                          onChanged: (value) {
                            setState(() => _announcements = value);
                          },
                        ),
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
