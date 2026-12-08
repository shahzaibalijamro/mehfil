import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../constants/app_endpoints.dart';
import '../../../../controllers/event_controller.dart';
import '../../../../controllers/guest_book_controller.dart';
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
  late GuestItem _guest;
  bool _isResettingCredentials = false;

  @override
  void initState() {
    super.initState();
    _guest = widget.guest;
  }

  Future<void> _resetCredentials(ThemeData theme) async {
    if (_isResettingCredentials || !Get.isRegistered<GuestBookController>()) {
      return;
    }
    setState(() => _isResettingCredentials = true);
    try {
      final updated = await Get.find<GuestBookController>()
          .resetGuestCredentials(
            eventId: widget.event?.id ?? _guest.eventId,
            guestId: _guest.id,
          );
      if (!mounted) return;
      if (updated != null) {
        setState(() => _guest = updated);
        Get.snackbar(
          'Credentials Ready',
          'A fresh temporary password has been generated.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: theme.colorScheme.primary,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Get.snackbar(
        'Reset Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: theme.colorScheme.error,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      if (mounted) {
        setState(() => _isResettingCredentials = false);
      }
    }
  }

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
      guest: _guest,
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
                        'For ${_guest.name} (Party of ${_guest.partySize})',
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
            if (_guest.email.isNotEmpty && _guest.password.isNotEmpty) ...[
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
                            'Email: ${_guest.email}',
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            'Password: ${_guest.password}',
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
                        'Email: ${_guest.email}\nPassword: ${_guest.password}',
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
            ] else if (_guest.email.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: customColors.roleSwitchBackground,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: customColors.inputBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Guest Email: ${_guest.email}',
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Passwords are stored securely and only shown once on creation.',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: customColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: _isResettingCredentials
                          ? null
                          : () => _resetCredentials(theme),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.key_rounded, size: 16),
                      label: Text(
                        _isResettingCredentials
                            ? 'Generating...'
                            : 'Reset & show new password',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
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
