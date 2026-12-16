import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../constants/app_endpoints.dart';
import '../../../controllers/event_controller.dart';
import '../../../controllers/guest_book_controller.dart';
import '../../../controllers/invitation_controller.dart';
import '../../../services/invite_share_service.dart';
import '../../../theme/app_theme.dart';
import '../../auth/widgets/custom_button.dart';
import '../../auth/widgets/custom_text_field.dart';
import '../guest-book/widgets/guest_list_card.dart';
import '../widgets/host_header.dart';
import 'widgets/invitation_card.dart';

class InvitationSendView extends StatefulWidget {
  const InvitationSendView({super.key});

  @override
  State<InvitationSendView> createState() => _InvitationSendViewState();
}

class _InvitationSendViewState extends State<InvitationSendView> {
  final GlobalKey _cardKey = GlobalKey();
  String? _selectedGuestId;
  bool _isQuickInviting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final invCtrl = Get.find<InvitationController>();
      final event = _resolveLinkedEvent(invCtrl);
      if (event != null && Get.isRegistered<GuestBookController>()) {
        Get.find<GuestBookController>().loadForEvent(event.id);
      }
    });
  }

  AppEvent? _resolveLinkedEvent(InvitationController invitationController) {
    if (!Get.isRegistered<EventController>()) return null;
    final eventController = Get.find<EventController>();
    final id = invitationController.selectedEventId.value;
    if (id != null) {
      return eventController.getById(id);
    }
    return eventController.events.isNotEmpty
        ? eventController.events.first
        : null;
  }

  GuestItem? _resolveSelectedGuest(
    GuestBookController? guestBook,
    AppEvent? event,
  ) {
    if (guestBook == null) return null;
    final list = event != null
        ? guestBook.guestsForEvent(event.id)
        : guestBook.guests.toList();
    if (list.isEmpty) return null;
    if (_selectedGuestId != null) {
      final matched = list.firstWhereOrNull((g) => g.id == _selectedGuestId);
      if (matched != null) return matched;
    }
    return null;
  }

  void _openQuickInviteSheet(BuildContext context, AppEvent? event) {
    final guestBook = Get.isRegistered<GuestBookController>()
        ? Get.find<GuestBookController>()
        : Get.put(GuestBookController());
    final theme = Theme.of(context);
    final customColors = context.customColors;

    guestBook.resetInviteForm(eventId: event?.id);

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.only(
          left: 22,
          right: 22,
          top: 24,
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
              const SizedBox(height: 18),
              Text(
                'Invite Guest & Generate Login',
                style: GoogleFonts.poppins(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 14),
              CustomTextField(
                label: 'Guest Name',
                hint: 'e.g. Sarah Jenkins',
                controller: guestBook.nameController,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Guest Email (Optional)',
                hint: 'Leave blank to auto-generate',
                keyboardType: TextInputType.emailAddress,
                controller: guestBook.emailController,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Party Size',
                hint: '1',
                keyboardType: TextInputType.number,
                controller: guestBook.partySizeController,
              ),
              const SizedBox(height: 20),
              CustomButton(
                text: 'Create Guest Credentials',
                isLoading: _isQuickInviting,
                onPressed: () async {
                  final name = guestBook.nameController.text.trim();
                  if (name.isEmpty) return;
                  final party =
                      int.tryParse(guestBook.partySizeController.text.trim()) ??
                      1;
                  setState(() => _isQuickInviting = true);
                  try {
                    final created = await guestBook.inviteGuest(
                      name: name,
                      partySize: party,
                      eventId: event?.id ?? '',
                      email: guestBook.emailController.text.trim(),
                    );
                    guestBook.resetInviteForm(eventId: event?.id);
                    Get.back();
                    if (mounted) {
                      setState(() {
                        _selectedGuestId = created.id;
                      });
                    }
                  } catch (e) {
                    Get.snackbar(
                      'Invite Failed',
                      e.toString(),
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: theme.colorScheme.error,
                      colorText: Colors.white,
                      margin: const EdgeInsets.all(16),
                    );
                  } finally {
                    if (mounted) {
                      setState(() => _isQuickInviting = false);
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = context.customColors;
    final invitationController = Get.find<InvitationController>();
    final guestBook = Get.isRegistered<GuestBookController>()
        ? Get.find<GuestBookController>()
        : null;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          children: [
            HostHeader(
              badgeText: 'HOST PANEL',
              title: 'Send invitation',
              showBackButton: true,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
              child: Obx(() {
                final event = _resolveLinkedEvent(invitationController);
                final design = invitationController.toDesign();
                final availableGuests = guestBook != null
                    ? (event != null
                          ? guestBook.guestsForEvent(event.id)
                          : guestBook.guests.toList())
                    : <GuestItem>[];
                final selectedGuest = _resolveSelectedGuest(guestBook, event);
                final message = InviteShareService.buildInviteMessage(
                  event: event,
                  design: design,
                  guest: selectedGuest,
                );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: RepaintBoundary(
                        key: _cardKey,
                        child: const LiveInvitationCard(),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Guest selector + quick invite
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Sending to guest',
                          style: GoogleFonts.poppins(
                            color: theme.colorScheme.onSurface,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _openQuickInviteSheet(context, event),
                          icon: const Icon(Icons.person_add_alt_1_rounded, size: 16),
                          label: Text(
                            'Invite new',
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: customColors.cardBackground,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: customColors.inputBorder),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String?>(
                          value: selectedGuest?.id,
                          isExpanded: true,
                          dropdownColor: customColors.cardBackground,
                          style: GoogleFonts.poppins(
                            color: theme.colorScheme.onSurface,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('General invite (no guest login)'),
                            ),
                            ...availableGuests.map(
                              (g) => DropdownMenuItem<String?>(
                                value: g.id,
                                child: Text(
                                  '${g.name} (Party of ${g.partySize})',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedGuestId = value;
                            });
                          },
                        ),
                      ),
                    ),

                    if (selectedGuest != null &&
                        selectedGuest.email.isNotEmpty &&
                        selectedGuest.password.isNotEmpty) ...[
                      const SizedBox(height: 14),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Guest Sign-in Credentials',
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Email: ${selectedGuest.email}',
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              'Password: ${selectedGuest.password}',
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),
                    CustomButton(
                      text: 'Send on WhatsApp',
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: Colors.white,
                      onPressed: () {
                        invitationController.saveToSelectedEvent();
                        InviteShareService.shareOnWhatsApp(message);
                      },
                    ),
                    const SizedBox(height: 10),
                    CustomButton(
                      text: 'Share card & message',
                      onPressed: () {
                        invitationController.saveToSelectedEvent();
                        InviteShareService.shareCardAndMessage(
                          repaintBoundaryKey: _cardKey,
                          message: message,
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    CustomButton(
                      text: 'Copy invite message',
                      isOutlined: true,
                      onPressed: () =>
                          InviteShareService.copyInviteMessage(message),
                    ),
                    const SizedBox(height: 10),
                    CustomButton(
                      text: 'Edit again',
                      isOutlined: true,
                      onPressed: () => Get.back(),
                    ),
                    const SizedBox(height: 10),
                    CustomButton(
                      text: 'Back to templates',
                      isOutlined: true,
                      onPressed: () => Get.until(
                        (route) => route.settings.name == AppEndpoints.mainScreen,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
