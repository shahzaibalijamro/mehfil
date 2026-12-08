import 'package:flutter/material.dart';

import '../../widgets/app_header.dart';

class AuthScaffold extends StatelessWidget {
  final String? badgeText;
  final String subtitle;
  final String title;
  final Widget body;
  final Widget? footerContent;
  final double headerHeight;
  final bool overlapHeader;

  const AuthScaffold({
    super.key,
    this.badgeText,
    required this.subtitle,
    required this.title,
    required this.body,
    this.footerContent,
    this.headerHeight = 150,
    this.overlapHeader = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              badgeText: badgeText,
              subtitle: subtitle,
              title: title,
              bottomPadding: 32,
            ),

            // Body Content (optionally overlapping the bottom of header)
            if (overlapHeader)
              Transform.translate(offset: const Offset(0, -20), child: body)
            else
              body,

            // Optional Footer Content below the card
            if (footerContent != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: footerContent!,
              ),
            ],
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}
