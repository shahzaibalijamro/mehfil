import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../constants/app_endpoints.dart';
import '../../../../controllers/event_controller.dart';
import '../../../../controllers/invitation_controller.dart';
import '../../../../models/event_invitation_design.dart';
import '../../../../services/invite_share_service.dart';
import '../../../../theme/app_theme.dart';
import '../../../auth/widgets/custom_button.dart';
import '../../invitation/widgets/invitation_card.dart';
import 'guest_list_card.dart';

class InviteShareSheet extends StatefulWidget {
  final GuestItem guest;
  final AppEvent? event;

  const InviteShareSheet({
    super.key,
    required this.guest,
    this.event,
  });

  static void show(
    BuildContext context, {
    required GuestItem guest,
    AppEvent? event,
  }) {
    Get.bottomSheet(
      InviteShareSheet(guest: guest, event: event),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  State<InviteShareSheet> createState() => _InviteShareSheetState();
}

class _InviteShareSheetState extends State<InviteShareSheet> {
  final GlobalKey _cardKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = context.customColors;
    final eventCtrl = Get.isRegistered<EventController>()
        ? Get.find<EventController>()
        : null;
    final event = widget.event != null && eventCtrl != null
        ? (eventCtrl.getById(widget.event!.id) ?? widget.event)
        : widget.event;

    final design = event != null && eventCtrl != null
        ? eventCtrl.effectiveInvitationDesign(event)
        : EventInvitationDesign.defaultForEvent(
            title: 'Event Invitation',
            hostName: 'Mehfil Host',
            dateTime: 'Upcoming Event',
            venue: 'Venue TBA',
          );

    final message = InviteShareService.buildInviteMessage(
      event: event,
      design: design,
      guest: widget.guest,
    );

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      padding: EdgeInsets.only(
        left: 22,
        right: 22,
        top: 18,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: customColors.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: customColors.inputBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Invitation Ready',
                        style: GoogleFonts.poppins(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        'For ${widget.guest.name} (Party of ${widget.guest.partySize})',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          color: customColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (event != null)
                  TextButton.icon(
                    onPressed: () {
                      final invCtrl = Get.isRegistered<InvitationController>()
                          ? Get.find<InvitationController>()
                          : Get.put(InvitationController());
                      invCtrl.bindToEvent(event);
                      Get.back();
                      Get.toNamed(AppEndpoints.invitationEditor);
                    },
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: Text(
                      'Customize',
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),

            // Card preview wrapped in RepaintBoundary for PNG sharing
            Center(
              child: SizedBox(
                width: 210,
                child: RepaintBoundary(
                  key: _cardKey,
                  child: InvitationCard(
                    bgColor: design.bgColor,
                    textColor: design.textColor,
                    fontFamily: design.fontFamily,
                    intro: design.intro,
                    name1: design.name1,
                    name2: design.name2,
                    dateTime: design.dateTime,
                    venue: design.venue,
                    showDetails: design.showDetails,
                    small: true,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Guest Sign-in Credentials
            if (widget.guest.email.isNotEmpty &&
                widget.guest.password.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: theme.colorScheme.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Guest Login Credentials',
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Email: ${widget.guest.email}',
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            'Password: ${widget.guest.password}',
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Copy credentials',
                      onPressed: () => InviteShareService.copyInviteMessage(
                        'Email: ${widget.guest.email}\nPassword: ${widget.guest.password}',
                        title: 'Credentials Copied',
                        subtitle: 'Guest login details copied to clipboard.',
                      ),
                      icon: Icon(
                        Icons.copy_rounded,
                        size: 20,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            CustomButton(
              text: 'Send on WhatsApp',
              backgroundColor: const Color(0xFF25D366),
              foregroundColor: Colors.white,
              onPressed: () => InviteShareService.shareOnWhatsApp(message),
            ),
            const SizedBox(height: 10),
            CustomButton(
              text: 'Share card & details',
              onPressed: () => InviteShareService.shareCardAndMessage(
                repaintBoundaryKey: _cardKey,
                message: message,
              ),
            ),
            const SizedBox(height: 10),
            CustomButton(
              text: 'Copy invite message',
              isOutlined: true,
              onPressed: () => InviteShareService.copyInviteMessage(message),
            ),
          ],
        ),
      ),
    );
  }
}
