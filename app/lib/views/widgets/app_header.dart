import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../constants/app_colors.dart';
import '../../theme/app_theme.dart';

/// Shared curved header used across Auth, Host, and Guest screens.
class AppHeader extends StatelessWidget {
  final String? badgeText;
  final Color? badgeBackgroundColor;
  final Color? badgeTextColor;
  final String? avatarInitials;
  final String? subtitle;
  final String title;
  final Widget? action;
  final Widget? extraContent;
  final bool showBackButton;
  final double bottomPadding;
  final int? titleMaxLines;

  const AppHeader({
    super.key,
    this.badgeText,
    this.badgeBackgroundColor,
    this.badgeTextColor,
    this.avatarInitials,
    this.subtitle,
    required this.title,
    this.action,
    this.extraContent,
    this.showBackButton = false,
    this.bottomPadding = 24,
    this.titleMaxLines,
  });

  @override
  Widget build(BuildContext context) {
    final customColors = context.customColors;
    final canPop = showBackButton && Navigator.canPop(context);
    final hasBadge = badgeText != null && badgeText!.isNotEmpty;

    return SafeArea(
      bottom: false,
      child: ClipRRect(
        borderRadius: const BorderRadiusDirectional.only(
          bottomStart: Radius.circular(28),
          bottomEnd: Radius.circular(28),
        ),
        child: Container(
          width: double.infinity,
          color: customColors.headerBackground,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Top-right decorative circular accent
              Positioned(
                top: -50,
                right: -40,
                child: IgnorePointer(
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: customColors.headerCircle,
                    ),
                  ),
                ),
              ),

              // Header Content
              Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, bottomPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (canPop) ...[
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                              const SizedBox(width: 10),
                            ],
                            if (hasBadge)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      badgeBackgroundColor ??
                                      customColors.badgeBackground,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  badgeText!.toUpperCase(),
                                  style: GoogleFonts.plusJakartaSans(
                                    color:
                                        badgeTextColor ??
                                        customColors.badgeText,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              )
                            else
                              const SizedBox(height: 28),
                          ],
                        ),
                        if (avatarInitials != null &&
                            avatarInitials!.isNotEmpty)
                          Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color:
                                  badgeBackgroundColor ??
                                  customColors.badgeBackground,
                            ),
                            child: Text(
                              avatarInitials!.toUpperCase(),
                              style: GoogleFonts.plusJakartaSans(
                                color: badgeTextColor ?? customColors.badgeText,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          )
                        else
                          const SizedBox(height: 36),
                      ],
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      Text(
                        subtitle!,
                        style: GoogleFonts.plusJakartaSans(
                          color: AppColors.badgeSubtitle,
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          height: 1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              height: 1.25,
                            ),
                            maxLines: titleMaxLines,
                            overflow: titleMaxLines != null
                                ? TextOverflow.ellipsis
                                : null,
                          ),
                        ),
                        if (action != null) ...[
                          const SizedBox(width: 12),
                          action!,
                        ],
                      ],
                    ),
                    if (extraContent != null) ...[
                      const SizedBox(height: 14),
                      extraContent!,
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
