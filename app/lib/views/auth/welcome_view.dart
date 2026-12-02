import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_endpoints.dart';
import '../../theme/app_theme.dart';
import 'widgets/auth_card.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/custom_button.dart';

/// Initial role-selection screen shown after the splash screen.
class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AuthScaffold(
      subtitle: 'Choose how to continue',
      title: 'Welcome to Mehfil',
      overlapHeader: false,
      body: Column(
        children: [
          const SizedBox(height: 16),
          _RoleOptionCard(
            badgeLabel: 'HOST',
            badgeBackgroundColor: isDark
                ? theme.colorScheme.primary.withValues(alpha: 0.22)
                : const Color(0xFFEDE2F9),
            badgeTextColor: isDark
                ? theme.colorScheme.secondary
                : AppColors.primary,
            title: 'I am planning an event',
            description: 'Create events, invite guests and manage everything.',
            buttonText: 'Continue as Host',
            onPressed: () => Get.toNamed(AppEndpoints.hostLogin),
          ),
          const SizedBox(height: 18),
          _RoleOptionCard(
            badgeLabel: 'GUEST',
            badgeBackgroundColor: isDark
                ? AppColors.yellow.withValues(alpha: 0.2)
                : const Color(0xFFF6EBD2),
            badgeTextColor: isDark
                ? AppColors.yellow
                : const Color(0xFF4A3512),
            title: 'I was invited',
            description: 'See invitations, RSVP and browse the gift registry.',
            buttonText: 'Continue as Guest',
            buttonBackgroundColor: AppColors.yellow,
            buttonForegroundColor: const Color(0xFF201C26),
            onPressed: () => Get.toNamed(AppEndpoints.guestSignin),
          ),
        ],
      ),
    );
  }
}

class _RoleOptionCard extends StatelessWidget {
  final String badgeLabel;
  final Color badgeBackgroundColor;
  final Color badgeTextColor;
  final String title;
  final String description;
  final String buttonText;
  final Color? buttonBackgroundColor;
  final Color? buttonForegroundColor;
  final VoidCallback onPressed;

  const _RoleOptionCard({
    required this.badgeLabel,
    required this.badgeBackgroundColor,
    required this.badgeTextColor,
    required this.title,
    required this.description,
    required this.buttonText,
    this.buttonBackgroundColor,
    this.buttonForegroundColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = context.customColors;

    return AuthCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: badgeBackgroundColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              badgeLabel.toUpperCase(),
              style: GoogleFonts.plusJakartaSans(
                color: badgeTextColor,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              color: theme.colorScheme.onSurface,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: GoogleFonts.plusJakartaSans(
              color: customColors.textMuted,
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          CustomButton(
            text: buttonText,
            backgroundColor: buttonBackgroundColor,
            foregroundColor: buttonForegroundColor,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}
