import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';

import '../../../constants/app_endpoints.dart';
import '../../../constants/user_roles.dart';
import '../../../controllers/auth_controller.dart';
import '../../../controllers/event_controller.dart';
import '../../../models/location_selection.dart';
import '../../../theme/app_theme.dart';
import '../../auth/widgets/custom_button.dart';
import '../widgets/host_header.dart';
import 'widgets/event_input_field.dart';
import 'widgets/map_pin_card.dart';

class CreateEventView extends StatefulWidget {
  const CreateEventView({super.key});

  @override
  State<CreateEventView> createState() => _CreateEventViewState();
}

class _CreateEventViewState extends State<CreateEventView> {
  static const List<String> _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final _hostNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _eventDateController = TextEditingController();
  final _venueController = TextEditingController();
  final _totalGuestsController = TextEditingController();
  final _guestsPerTableController = TextEditingController();

  String _selectedFunctionType = 'Wedding';
  DateTime? _selectedDate;
  LatLng? _selectedLocation;
  bool _isCreating = false;
  final List<String> _functionTypes = [
    'Wedding',
    'Birthday',
    'Corporate Event',
    'Engagement',
    'Anniversary',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<AuthController>()) {
      final host = Get.find<AuthController>().userForRole(UserRole.host);
      if (host != null) {
        _hostNameController.text = host.fullName;
        _emailController.text = host.email;
        _phoneController.text = host.phone;
      }
    }
  }

  @override
  void dispose() {
    _hostNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _eventDateController.dispose();
    _venueController.dispose();
    _totalGuestsController.dispose();
    _guestsPerTableController.dispose();
    super.dispose();
  }

  String _formatEventDate(DateTime date) {
    final month = _monthNames[date.month - 1];
    return '${date.day.toString().padLeft(2, '0')} $month ${date.year}';
  }

  Future<void> _pickDate() async {
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var initialDate = _selectedDate ?? today;
    if (initialDate.isBefore(today)) {
      initialDate = today;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: DateTime(now.year + 5, 12, 31),
      helpText: 'Select event date',
    );

    if (picked == null || !mounted) return;
    setState(() {
      _selectedDate = picked;
      _eventDateController.text = _formatEventDate(picked);
    });
  }

  Future<void> _pickLocation() async {
    final result = await Get.toNamed<dynamic>(
      AppEndpoints.locationPicker,
      arguments: LocationPickerArgs(
        initialSelection: _selectedLocation,
        initialVenueName: _venueController.text,
      ),
    );

    if (result is! LocationSelection || !mounted) return;
    setState(() {
      _selectedLocation = result.point;
      _venueController.text = result.venueName;
    });
  }

  Future<void> _createEvent() async {
    final theme = Theme.of(context);
    final hostName = _hostNameController.text.trim();

    if (hostName.isEmpty || _selectedDate == null) {
      Get.snackbar(
        'Missing Details',
        'Please enter host name and select the event date.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: theme.colorScheme.error,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      );
      return;
    }

    FocusScope.of(context).unfocus();

    final totalGuests =
        int.tryParse(_totalGuestsController.text.trim()) ?? 0;
    final guestsPerTable =
        int.tryParse(_guestsPerTableController.text.trim()) ?? 8;
    final venue = _venueController.text.trim();

    setState(() => _isCreating = true);
    try {
      await Get.find<EventController>().createEvent(
        hostName: hostName,
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        eventDate: _selectedDate!,
        totalGuests: totalGuests,
        guestsPerTable: guestsPerTable,
        functionType: _selectedFunctionType,
        venue: venue.isEmpty ? null : venue,
        latitude: _selectedLocation?.latitude,
        longitude: _selectedLocation?.longitude,
      );

      if (!mounted) return;
      Get.back();
      Get.snackbar(
        'Event Created',
        'Event details saved successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: theme.colorScheme.primary,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      if (!mounted) return;
      Get.snackbar(
        'Create Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: theme.colorScheme.error,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      );
    } finally {
      if (mounted) {
        setState(() => _isCreating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = context.customColors;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Curved Header
            HostHeader(
              badgeText: 'HOST PANEL',
              title: 'Create new event',
              showBackButton: true,
            ),

            // Form Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Host full name
                  EventInputField(
                    label: 'Host full name',
                    controller: _hostNameController,
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),

                  // Email address
                  EventInputField(
                    label: 'Email address',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),

                  // Phone number
                  EventInputField(
                    label: 'Phone number',
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),

                  // Event date (native date picker)
                  EventInputField(
                    label: 'Event date',
                    controller: _eventDateController,
                    readOnly: true,
                    onTap: _pickDate,
                    hint: 'Select event date',
                    suffixIcon: Icon(
                      Icons.calendar_today_rounded,
                      size: 20,
                      color: customColors.textPlaceholder,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Total guests, Guests per table Row (2 columns)
                  Row(
                    children: [
                      Expanded(
                        child: EventInputField(
                          label: 'Total guests',
                          controller: _totalGuestsController,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: EventInputField(
                          label: 'Guests per table',
                          controller: _guestsPerTableController,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Function type dropdown
                  Text(
                    'Function type',
                    style: GoogleFonts.poppins(
                      color: theme.colorScheme.onSurface,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: customColors.inputFill,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: customColors.inputBorder,
                        width: 1.2,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedFunctionType,
                        icon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: theme.colorScheme.onSurface,
                          size: 24,
                        ),
                        isExpanded: true,
                        dropdownColor: customColors.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                        style: GoogleFonts.poppins(
                          color: theme.colorScheme.onSurface,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                        ),
                        items: _functionTypes.map((String type) {
                          return DropdownMenuItem<String>(
                            value: type,
                            child: Text(type),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() {
                              _selectedFunctionType = newValue;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Live venue map (tap to open the full-screen picker)
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _venueController,
                    builder: (context, value, _) {
                      return MapPinCard(
                        selectedLocation: _selectedLocation,
                        venueName: value.text,
                        onTap: _pickLocation,
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // Editable venue name auto-filled from the map
                  EventInputField(
                    label: 'Venue name',
                    controller: _venueController,
                    hint: 'Auto-filled from the map — you can edit it',
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: 24),

                  // Create event button
                  CustomButton(
                    text: 'Create event',
                    isLoading: _isCreating,
                    onPressed: _createEvent,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
