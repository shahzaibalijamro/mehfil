import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../theme/app_theme.dart';

enum GuestStatus {
  accepted('Accepted', Color(0xFFE2F5EA), Color(0xFF1E5B35)),
  pending('Pending', Color(0xFFFDF0D5), Color(0xFF8B5A16)),
  cancelled('Cancelled', Color(0xFFFDE5E5), Color(0xFF9E2A2B));

  final String label;
  final Color backgroundColor;
  final Color textColor;

  const GuestStatus(this.label, this.backgroundColor, this.textColor);
}

class GuestItem {
  final String id;
  final String name;
  final int partySize;
  final GuestStatus status;
  final String eventId;
  final String guestUserId;
  final String email;
  final String password;

  const GuestItem({
    this.id = '',
    required this.name,
    required this.partySize,
    required this.status,
    this.eventId = '',
    this.guestUserId = '',
    this.email = '',
    this.password = '',
  });

  factory GuestItem.fromJson(
    Map<String, dynamic> json, {
    String? temporaryPassword,
  }) {
    final rawStatus = (json['status'] ?? 'pending').toString().toLowerCase();
    final status = switch (rawStatus) {
      'accepted' => GuestStatus.accepted,
      'cancelled' => GuestStatus.cancelled,
      _ => GuestStatus.pending,
    };

    return GuestItem(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      partySize: (json['partySize'] as num?)?.toInt() ?? 1,
      status: status,
      eventId: (json['eventId'] ?? '').toString(),
      guestUserId: (json['guestUserId'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      password: temporaryPassword ?? '',
    );
  }

  GuestItem copyWith({
    String? id,
    String? name,
    int? partySize,
    GuestStatus? status,
    String? eventId,
    String? guestUserId,
    String? email,
    String? password,
  }) {
    return GuestItem(
      id: id ?? this.id,
      name: name ?? this.name,
      partySize: partySize ?? this.partySize,
      status: status ?? this.status,
      eventId: eventId ?? this.eventId,
      guestUserId: guestUserId ?? this.guestUserId,
      email: email ?? this.email,
      password: password ?? this.password,
    );
  }
}

class GuestListCard extends StatelessWidget {
  final GuestItem guest;
  final String? eventTitle;
  final VoidCallback? onShareInvite;

  const GuestListCard({
    super.key,
    required this.guest,
    this.eventTitle,
    this.onShareInvite,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = context.customColors;

    final initial = guest.name.trim().isNotEmpty
        ? guest.name.trim()[0].toUpperCase()
        : 'G';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: customColors.cardBackground,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: customColors.cardShadow,
            blurRadius: 16,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          // Circular Avatar with Guest Initial
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Color(0xFFEADBFA), // Light purple avatar background
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              initial,
              style: GoogleFonts.poppins(
                color: const Color(0xFF561A83),
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Guest Name and Party size
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  guest.name,
                  style: GoogleFonts.poppins(
                    color: theme.colorScheme.onSurface,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  eventTitle != null && eventTitle!.isNotEmpty
                      ? 'Party of ${guest.partySize} · $eventTitle'
                      : 'Party of ${guest.partySize}',
                  style: GoogleFonts.poppins(
                    color: customColors.textMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          if (onShareInvite != null) ...[
            IconButton(
              onPressed: onShareInvite,
              tooltip: 'Share invite & credentials',
              padding: const EdgeInsets.all(6),
              constraints: const BoxConstraints(),
              icon: Icon(
                Icons.share_outlined,
                size: 19,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 8),
          ],

          // Status Badge Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: guest.status.backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              guest.status.label,
              style: GoogleFonts.poppins(
                color: guest.status.textColor,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
