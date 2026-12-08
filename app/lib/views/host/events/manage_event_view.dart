import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../controllers/event_controller.dart';
import '../../auth/widgets/custom_button.dart';
import '../widgets/host_header.dart';
import 'widgets/countdown_timer_row.dart';
import 'widgets/event_input_field.dart';
import 'widgets/event_segmented_tabs.dart';
import 'widgets/timeline_card.dart';

class ManageEventView extends StatefulWidget {
  final Future<List<String>> Function()? pickPhotos;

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
      final paths = widget.pickPhotos != null
          ? await widget.pickPhotos!()
          : (await ImagePicker().pickMultiImage())
                .map((file) => file.path)
                .toList();

      if (!mounted || paths.isEmpty) return;

      final previousCount = event.photoPaths.length;
      eventController.addPhotosToEvent(event.id, paths);
      final addedCount =
          (eventController.getById(event.id)?.photoPaths.length ?? previousCount) -
          previousCount;

      if (addedCount > 0) {
        Get.snackbar(
          'Photos Added',
          addedCount == 1
              ? '1 photo added to the event gallery.'
              : '$addedCount photos added to the event gallery.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: theme.colorScheme.primary,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        );
      }
    } catch (_) {
      if (!mounted) return;
      Get.snackbar(
        'Upload Failed',
        'Could not open photo gallery. Please check permissions and try again.',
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
                extraContent: CountdownTimerRow(
                  targetDate: event?.eventDate,
                ),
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
                          ? (index) {
                              eventController.removePhotoFromEvent(
                                event.id,
                                index,
                              );
                              Get.snackbar(
                                'Photo Removed',
                                'Photo removed from the event gallery.',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: theme.colorScheme.secondary,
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
                      onPressed: () {
                        if (_eventId != null) {
                          eventController.updateEvent(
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
                      },
                    ),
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
