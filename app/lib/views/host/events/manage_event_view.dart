import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../controllers/event_controller.dart';
import '../../../theme/app_theme.dart';
import '../../auth/widgets/custom_button.dart';
import '../widgets/host_header.dart';
import 'widgets/countdown_timer_row.dart';
import 'widgets/event_input_field.dart';
import 'widgets/event_segmented_tabs.dart';
import 'widgets/timeline_card.dart';

class ManageEventView extends StatefulWidget {
  final Future<List<XFile>> Function()? pickPhotos;

  const ManageEventView({super.key, this.pickPhotos});

  @override
  State<ManageEventView> createState() => _ManageEventViewState();
}

class _ManageEventViewState extends State<ManageEventView> {
  final _eventDateController = TextEditingController();
  final _timingsController = TextEditingController();
  final _locationController = TextEditingController();
  final _guestsController = TextEditingController();
  final _tablesController = TextEditingController();

  int _selectedTabIndex = 0;
  String? _eventId;
  bool _isPickingPhotos = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final eventController = Get.find<EventController>();
    final arg = Get.arguments;
    AppEvent? event;
    if (arg is String) {
      event = eventController.getById(arg);
    } else if (arg is AppEvent) {
      event = eventController.getById(arg.id) ?? arg;
    } else if (eventController.events.isNotEmpty) {
      event = eventController.events.first;
    }

    if (event != null) {
      _eventId = event.id;
      _eventDateController.text = event.formattedShortDate;
      _timingsController.text = event.timings;
      _locationController.text = event.venue;
      _guestsController.text = event.totalGuests.toString();
      _tablesController.text = event.tablesCount.toString();
    }
  }

  @override
  void dispose() {
    _eventDateController.dispose();
    _timingsController.dispose();
    _locationController.dispose();
    _guestsController.dispose();
    _tablesController.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadPhotos(
    BuildContext context,
    EventController eventController,
    AppEvent event,
  ) async {
    if (_isPickingPhotos) return;
    final theme = Theme.of(context);

    setState(() {
      _isPickingPhotos = true;
    });

    try {
      final files = widget.pickPhotos != null
          ? await widget.pickPhotos!()
          : await ImagePicker().pickMultiImage(imageQuality: 85);

      if (!mounted || files.isEmpty) return;

      final addedCount = await eventController.uploadAndAddPhotos(
        event.id,
        files,
      );

      if (!mounted) return;
      if (addedCount > 0) {
        Get.snackbar(
          'Photos Uploaded',
          addedCount == 1
              ? '1 photo uploaded to the event gallery.'
              : '$addedCount photos uploaded to the event gallery.',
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
        'Upload Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: theme.colorScheme.error,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPickingPhotos = false;
        });
      }
    }
  }

  Future<void> _showActivityDialog(
    BuildContext context,
    EventController eventController,
    AppEvent event, {
    EventActivityItem? existing,
  }) async {
    final theme = Theme.of(context);
    final customColors = context.customColors;
    final titleCtrl = TextEditingController(text: existing?.activity ?? '');
    final timeCtrl = TextEditingController(text: existing?.time ?? '');
    bool submitting = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: customColors.cardBackground,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                existing != null ? 'Edit Activity' : 'Add Activity',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Activity',
                      hintText: 'e.g. Guest Arrival & Welcome',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: timeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Time',
                      hintText: 'e.g. 7:00 PM',
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: submitting
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: submitting
                      ? null
                      : () async {
                          final activity = titleCtrl.text.trim();
                          final time = timeCtrl.text.trim();
                          if (activity.isEmpty || time.isEmpty) return;

                          setDialogState(() => submitting = true);
                          final err = existing != null
                              ? await eventController.updateActivity(
                                  event.id,
                                  existing.id,
                                  activity: activity,
                                  time: time,
                                )
                              : await eventController.addActivity(
                                  event.id,
                                  activity: activity,
                                  time: time,
                                );

                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop();
                          }
                          if (err != null) {
                            Get.snackbar(
                              'Activity Error',
                              err,
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: theme.colorScheme.error,
                              colorText: Colors.white,
                              margin: const EdgeInsets.all(16),
                            );
                          }
                        },
                  child: Text(submitting ? 'Saving...' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );

    titleCtrl.dispose();
    timeCtrl.dispose();
  }

  Future<void> _confirmDeleteEvent(
    BuildContext context,
    EventController eventController,
    AppEvent event,
  ) async {
    final theme = Theme.of(context);
    final customColors = context.customColors;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: customColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Delete ${event.title}?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'This will permanently remove the event, guest list, seating tables, and uploaded photos.',
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            color: customColors.textMuted,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final err = await eventController.deleteEvent(event.id);
    if (!mounted) return;
    if (err != null) {
      Get.snackbar(
        'Delete Failed',
        err,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: theme.colorScheme.error,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    Get.back();
    Get.snackbar(
      'Event Deleted',
      '${event.title} has been removed.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: theme.colorScheme.primary,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
    );
  }

  Future<void> _saveChanges(
    ThemeData theme,
    EventController eventController,
    AppEvent? event,
  ) async {
    if (_eventId == null) return;
    setState(() => _isSaving = true);

    final err = await eventController.updateEvent(
      id: _eventId!,
      eventDateText: _eventDateController.text,
      timings: _timingsController.text,
      location: _locationController.text,
      guests:
          int.tryParse(_guestsController.text.trim()) ??
          (event?.totalGuests ?? 0),
      tables:
          int.tryParse(_tablesController.text.trim()) ??
          (event?.tablesCount ?? 0),
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (err != null) {
      Get.snackbar(
        'Update Failed',
        err,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: theme.colorScheme.error,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    Get.back();
    Get.snackbar(
      'Changes Saved',
      'Event details have been updated successfully!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: theme.colorScheme.primary,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final eventController = Get.find<EventController>();

    return Obx(() {
      final event = _eventId != null
          ? eventController.getById(_eventId!)
          : (eventController.events.isNotEmpty
                ? eventController.events.first
                : null);

      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Curved Header with Countdown Timer
              HostHeader(
                badgeText: 'HOST PANEL',
                subtitle: event?.title ?? 'Event',
                title: 'Manage event',
                showBackButton: true,
                extraContent: CountdownTimerRow(targetDate: event?.eventDate),
              ),

              // Form & Management Content
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Event date and Timings Row (2 columns)
                    Row(
                      children: [
                        Expanded(
                          child: EventInputField(
                            label: 'Event date',
                            controller: _eventDateController,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: EventInputField(
                            label: 'Timings',
                            controller: _timingsController,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Location (Full width)
                    EventInputField(
                      label: 'Location',
                      controller: _locationController,
                    ),
                    const SizedBox(height: 16),

                    // Guests and Tables Row (2 columns)
                    Row(
                      children: [
                        Expanded(
                          child: EventInputField(
                            label: 'Guests',
                            controller: _guestsController,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: EventInputField(
                            label: 'Tables',
                            controller: _tablesController,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // Segmented Tabs: Timeline | Photos | Venue
                    EventSegmentedTabs(
                      selectedIndex: _selectedTabIndex,
                      onTabSelected: (index) {
                        setState(() {
                          _selectedTabIndex = index;
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Tab Content Card
                    TimelineCard(
                      activeTab: _selectedTabIndex,
                      venue: event?.venue,
                      latitude: event?.latitude,
                      longitude: event?.longitude,
                      activities: event?.activities,
                      onAddActivity: event != null
                          ? () => _showActivityDialog(
                              context,
                              eventController,
                              event,
                            )
                          : null,
                      onEditActivity: event != null
                          ? (item) => _showActivityDialog(
                              context,
                              eventController,
                              event,
                              existing: item,
                            )
                          : null,
                      onDeleteActivity: event != null
                          ? (item) async {
                              final err = await eventController.deleteActivity(
                                event.id,
                                item.id,
                              );
                              if (err != null) {
                                Get.snackbar(
                                  'Delete Failed',
                                  err,
                                  snackPosition: SnackPosition.BOTTOM,
                                  backgroundColor: theme.colorScheme.error,
                                  colorText: Colors.white,
                                  margin: const EdgeInsets.all(16),
                                );
                              }
                            }
                          : null,
                      photoPaths: event?.photoPaths ?? const [],
                      isUploadingPhotos: _isPickingPhotos,
                      onUploadPhotos: event != null
                          ? () => _pickAndUploadPhotos(
                              context,
                              eventController,
                              event,
                            )
                          : null,
                      onRemovePhoto: event != null
                          ? (index) async {
                              final err = await eventController
                                  .removePhotoFromEvent(event.id, index);
                              Get.snackbar(
                                err != null ? 'Remove Failed' : 'Photo Removed',
                                err ?? 'Photo removed from the event gallery.',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: err != null
                                    ? theme.colorScheme.error
                                    : theme.colorScheme.secondary,
                                colorText: Colors.white,
                                margin: const EdgeInsets.all(16),
                                duration: const Duration(seconds: 2),
                              );
                            }
                          : null,
                    ),
                    const SizedBox(height: 24),

                    // Save changes button
                    CustomButton(
                      text: 'Save changes',
                      isLoading: _isSaving,
                      onPressed: () =>
                          _saveChanges(theme, eventController, event),
                    ),
                    if (event != null) ...[
                      const SizedBox(height: 12),
                      CustomButton(
                        text: 'Delete event',
                        isOutlined: true,
                        backgroundColor: theme.colorScheme.error,
                        foregroundColor: theme.colorScheme.error,
                        onPressed: () => _confirmDeleteEvent(
                          context,
                          eventController,
                          event,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
