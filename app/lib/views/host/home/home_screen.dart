import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../constants/app_endpoints.dart';
import '../../../constants/user_roles.dart';
import '../../../controllers/auth_controller.dart';
import '../../../controllers/event_controller.dart';
import '../../../theme/app_theme.dart';
import '../../auth/widgets/custom_button.dart';
import '../widgets/host_header.dart';
import 'widgets/host_event_card.dart';

class HostHomeScreen extends StatefulWidget {
  const HostHomeScreen({super.key});

  @override
  State<HostHomeScreen> createState() => _HostHomeScreenState();
}

class _HostHomeScreenState extends State<HostHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<EventController>()) {
        Get.find<EventController>().fetchEvents();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = context.customColors;
    final authController = Get.find<AuthController>();
    final eventController = Get.find<EventController>();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: RefreshIndicator(
        onRefresh: eventController.fetchEvents,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Unified Reusable Host Header
              Obx(
                () => HostHeader(
                  badgeText: 'HOST PANEL',
                  subtitle: 'Welcome back',
                  title: authController.displayNameFor(UserRole.host),
                ),
              ),

              // Content Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Row: "Your events" & "<n> upcoming"
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Your events',
                          style: GoogleFonts.poppins(
                            color: theme.colorScheme.onSurface,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Obx(
                          () => Text(
                            '${eventController.events.length} upcoming',
                            style: GoogleFonts.poppins(
                              color: customColors.textMuted,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Event Cards List, Loading, or Empty State
                    Obx(() {
                      final events = eventController.events;
                      if (eventController.isLoading.value && events.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      if (events.isEmpty) {
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 28,
                          ),
                          decoration: BoxDecoration(
                            color: customColors.cardBackground,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: customColors.cardShadow,
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.event_note_outlined,
                                size: 40,
                                color: customColors.textMuted,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                eventController.errorMessage.value ??
                                    'No events yet',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  color: theme.colorScheme.onSurface,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tap "+ Add new event" below to create your first event.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  color: customColors.textMuted,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        itemCount: events.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          final event = events[index];
                          return HostEventCard(
                            event: HostEventItem(
                              title: event.title,
                              venue: event.venue,
                              day: event.day,
                              month: event.month,
                              badgeBackgroundColor: event.badgeBackgroundColor,
                              badgeTextColor: event.badgeTextColor,
                              onManage: () => Get.toNamed(
                                AppEndpoints.manageEvent,
                                arguments: event.id,
                              ),
                            ),
                          );
                        },
                      );
                    }),
                    const SizedBox(height: 22),

                    // "+ Add new event" Button
                    CustomButton(
                      text: '+ Add new event',
                      onPressed: () {
                        Get.toNamed(AppEndpoints.createEvent);
                      },
                    ),
                    const SizedBox(height: 24),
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
