import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../constants/app_endpoints.dart';
import '../../../controllers/event_controller.dart';
import '../../../controllers/guest_book_controller.dart';
import '../../../controllers/invitation_controller.dart';
import '../../../controllers/main_controller.dart';
import '../../../theme/app_theme.dart';
import '../../auth/widgets/custom_button.dart';
import '../../auth/widgets/custom_text_field.dart';
import '../widgets/host_header.dart';
import 'widgets/guest_list_card.dart';
import 'widgets/guest_stat_card.dart';
import 'widgets/invite_share_sheet.dart';
import 'widgets/seating_sheets.dart';
import 'widgets/seating_view.dart';

class HostGuestBookScreen extends StatefulWidget {
  const HostGuestBookScreen({super.key});

  @override
  State<HostGuestBookScreen> createState() => _HostGuestBookScreenState();
}

class _HostGuestBookScreenState extends State<HostGuestBookScreen> {
  final GuestBookController controller = Get.isRegistered<GuestBookController>()
      ? Get.find<GuestBookController>()
      : Get.put(GuestBookController());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.ensureLoadedForFirstEvent();
    });
  }

  void _openInviteGuestSheet(BuildContext context) {
    final customColors = context.customColors;
    final theme = Theme.of(context);
    final eventController = Get.isRegistered<EventController>()
        ? Get.find<EventController>()
        : null;

    controller.resetInviteForm();
    bool isInviting = false;

    Get.bottomSheet(
      StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          return Container(
            padding: EdgeInsets.only(
              left: 22,
              right: 22,
              top: 24,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            decoration: BoxDecoration(
              color: customColors.cardBackground,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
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
                    'Invite a Guest',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (eventController != null)
                    Obx(() {
                      final events = eventController.events;
                      if (events.isEmpty) {
                        return Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: customColors.roleSwitchBackground,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: customColors.inputBorder),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'No events yet. Create an event to attach its card, photos & venue.',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: customColors.textMuted,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Get.back();
                                  Get.toNamed(AppEndpoints.createEvent);
                                },
                                child: const Text('Create'),
                              ),
                            ],
                          ),
                        );
                      }

                      final selectedId = controller.selectedEventId.value;
                      final selectedEvent =
                          (selectedId != null
                              ? eventController.getById(selectedId)
                              : null) ??
                          events.first;
                      final hasCustomCard =
                          selectedEvent.invitationDesign != null;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Event',
                            style: GoogleFonts.poppins(
                              color: theme.colorScheme.onSurface,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: customColors.inputFill,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: customColors.inputBorder,
                              ),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedEvent.id,
                                isExpanded: true,
                                dropdownColor: customColors.cardBackground,
                                style: GoogleFonts.poppins(
                                  color: theme.colorScheme.onSurface,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                                items: events.map((e) {
                                  return DropdownMenuItem<String>(
                                    value: e.id,
                                    child: Text(
                                      '${e.title} · ${e.formattedShortDate}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  controller.selectedEventId.value = value;
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                hasCustomCard
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.style_outlined,
                                size: 15,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  hasCustomCard
                                      ? 'Custom invitation card linked'
                                      : 'Default event card will be used',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: customColors.textMuted,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  final invCtrl =
                                      Get.isRegistered<InvitationController>()
                                      ? Get.find<InvitationController>()
                                      : Get.put(InvitationController());
                                  invCtrl.bindToEvent(selectedEvent);
                                  Get.back();
                                  if (Get.isRegistered<MainController>()) {
                                    Get.find<MainController>().switchScreens(2);
                                  }
                                },
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  hasCustomCard ? 'Edit card' : 'Design card',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                      );
                    }),
                  CustomTextField(
                    label: 'Guest Name',
                    hint: 'e.g. Sarah Jenkins',
                    controller: controller.nameController,
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    label: 'Guest Email (Optional)',
                    hint: 'Leave blank to auto-generate login email',
                    keyboardType: TextInputType.emailAddress,
                    controller: controller.emailController,
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    label: 'Party Size',
                    hint: '1',
                    keyboardType: TextInputType.number,
                    controller: controller.partySizeController,
                  ),
                  const SizedBox(height: 22),
                  CustomButton(
                    text: 'Create & Share Invite',
                    isLoading: isInviting,
                    onPressed: () async {
                      final guestName = controller.nameController.text.trim();
                      if (guestName.isEmpty) {
                        Get.snackbar(
                          'Name Required',
                          'Please enter the guest name.',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: theme.colorScheme.error,
                          colorText: Colors.white,
                          margin: const EdgeInsets.all(16),
                        );
                        return;
                      }

                      final party =
                          int.tryParse(
                            controller.partySizeController.text.trim(),
                          ) ??
                          1;
                      final email = controller.emailController.text.trim();
                      final eventId =
                          controller.selectedEventId.value ??
                          (eventController != null &&
                                  eventController.events.isNotEmpty
                              ? eventController.events.first.id
                              : '');

                      setSheetState(() => isInviting = true);
                      try {
                        final createdGuest = await controller.inviteGuest(
                          name: guestName,
                          partySize: party,
                          eventId: eventId,
                          email: email,
                        );
                        final linkedEvent = eventId.isNotEmpty
                            ? eventController?.getById(eventId)
                            : null;

                        controller.resetInviteForm(eventId: eventId);
                        Get.back();
                        if (context.mounted) {
                          InviteShareSheet.show(
                            context,
                            guest: createdGuest,
                            event: linkedEvent,
                          );
                        }
                      } catch (e) {
                        if (sheetContext.mounted) {
                          setSheetState(() => isInviting = false);
                        }
                        Get.snackbar(
                          'Invite Failed',
                          e.toString(),
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: theme.colorScheme.error,
                          colorText: Colors.white,
                          margin: const EdgeInsets.all(16),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Widget _buildEventSelector(BuildContext context) {
    if (!Get.isRegistered<EventController>()) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final customColors = context.customColors;
    final eventCtrl = Get.find<EventController>();

    return Obx(() {
      final events = eventCtrl.events;
      if (events.isEmpty) return const SizedBox.shrink();

      final currentId = controller.activeEventId.value;
      final selectedEvent =
          (currentId != null ? eventCtrl.getById(currentId) : null) ??
          events.first;

      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: customColors.cardBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: customColors.inputBorder),
          ),
          child: Row(
            children: [
              Icon(
                Icons.event_available_rounded,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedEvent.id,
                    isExpanded: true,
                    dropdownColor: customColors.cardBackground,
                    style: GoogleFonts.poppins(
                      color: theme.colorScheme.onSurface,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                    items: events.map((event) {
                      return DropdownMenuItem<String>(
                        value: event.id,
                        child: Text(
                          '${event.title} · ${event.formattedShortDate}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (id) {
                      if (id != null && id != controller.activeEventId.value) {
                        controller.loadForEvent(id);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildHeaderTabItem({
    required BuildContext context,
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final customColors = context.customColors;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Icon(
                  icon,
                  size: 16,
                  color: isSelected
                      ? customColors.headerBackground
                      : Colors.white.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: isSelected
                        ? customColors.headerBackground
                        : Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuestListView(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = context.customColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(
          () => Row(
            children: [
              Expanded(
                child: GuestStatCard(
                  count: '${controller.acceptedCount}',
                  label: 'Accepted',
                  backgroundColor: const Color(0xFFE2F5EA),
                  textColor: const Color(0xFF1E5B35),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GuestStatCard(
                  count: '${controller.pendingCount}',
                  label: 'Pending',
                  backgroundColor: const Color(0xFFFDF0D5),
                  textColor: const Color(0xFF8B5A16),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GuestStatCard(
                  count: '${controller.cancelledCount}',
                  label: 'Cancelled',
                  backgroundColor: const Color(0xFFFDE5E5),
                  textColor: const Color(0xFF9E2A2B),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Obx(
          () => Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: customColors.roleSwitchBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: GuestFilter.values.map((filter) {
                final isSelected = controller.selectedFilter.value == filter;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => controller.setFilter(filter),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? customColors.cardBackground
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: customColors.cardShadow,
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        filter.name[0].toUpperCase() + filter.name.substring(1),
                        style: GoogleFonts.poppins(
                          color: isSelected
                              ? theme.colorScheme.primary
                              : customColors.textMuted,
                          fontSize: 12.5,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Obx(() {
          if (controller.isLoading.value && controller.guests.isEmpty) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final list = controller.filteredGuests;
          if (list.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Text(
                  'No guests in this category',
                  style: GoogleFonts.poppins(
                    color: customColors.textMuted,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final guest = list[index];
              final linkedEvent =
                  guest.eventId.isNotEmpty &&
                      Get.isRegistered<EventController>()
                  ? Get.find<EventController>().getById(guest.eventId)
                  : null;
              return GuestListCard(
                guest: guest,
                eventTitle: linkedEvent?.title,
                onShareInvite: () => InviteShareSheet.show(
                  context,
                  guest: guest,
                  event: linkedEvent,
                ),
              );
            },
          );
        }),
        const SizedBox(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: RefreshIndicator(
        onRefresh: controller.refreshActiveEvent,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() {
                final isGuestList =
                    controller.selectedTab.value == GuestBookTab.guestList;

                return HostHeader(
                  badgeText: 'HOST PANEL',
                  title: 'Guest book',
                  action: ElevatedButton.icon(
                    onPressed: () {
                      if (isGuestList) {
                        _openInviteGuestSheet(context);
                      } else {
                        SeatingSheets.showAddOrEditTableSheet(
                          context,
                          controller,
                        );
                      }
                    },
                    icon: Icon(
                      isGuestList
                          ? Icons.person_add_rounded
                          : Icons.add_rounded,
                      size: 16,
                      color: const Color(0xFF281703),
                    ),
                    label: Text(
                      isGuestList ? 'Invite guest' : 'Add table',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF281703),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDDA853),
                      foregroundColor: const Color(0xFF281703),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  extraContent: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.15),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        _buildHeaderTabItem(
                          context: context,
                          title: 'Guest List',
                          icon: Icons.people_alt_rounded,
                          isSelected: isGuestList,
                          onTap: () =>
                              controller.setTab(GuestBookTab.guestList),
                        ),
                        _buildHeaderTabItem(
                          context: context,
                          title: 'Seating Management',
                          icon: Icons.table_restaurant_rounded,
                          isSelected: !isGuestList,
                          onTap: () => controller.setTab(GuestBookTab.seating),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildEventSelector(context),
                    Obx(() {
                      if (controller.selectedTab.value ==
                          GuestBookTab.guestList) {
                        return _buildGuestListView(context);
                      } else {
                        return SeatingView(controller: controller);
                      }
                    }),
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
