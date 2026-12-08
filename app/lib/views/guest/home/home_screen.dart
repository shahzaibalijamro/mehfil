import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../constants/app_endpoints.dart';
import '../../../controllers/auth_controller.dart';
import '../../../controllers/guest_home_controller.dart';
import '../../../theme/app_theme.dart';
import '../widgets/guest_header.dart';
import 'widgets/guest_invitation_card.dart';

class GuestHomeScreen extends StatefulWidget {
  const GuestHomeScreen({super.key});

  @override
  State<GuestHomeScreen> createState() => _GuestHomeScreenState();
}

class _GuestHomeScreenState extends State<GuestHomeScreen> {
  late final GuestHomeController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<GuestHomeController>()
        ? Get.find<GuestHomeController>()
        : Get.put(GuestHomeController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchInvitations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: RefreshIndicator(
        onRefresh: controller.fetchInvitations,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Get.isRegistered<AuthController>()
                  ? Obx(
                      () => GuestHeader(
                        badgeText: 'GUEST PANEL',
                        subtitle: 'Hello',
                        title: controller.guestName,
                      ),
                    )
                  : GuestHeader(
                      badgeText: 'GUEST PANEL',
                      subtitle: 'Hello',
                      title: controller.guestName,
                    ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 22,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your invitations',
                      style: GoogleFonts.poppins(
                        color: theme.colorScheme.onSurface,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Obx(() {
                      final items = controller.invitations;
                      if (controller.isLoading.value && items.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      if (items.isEmpty) {
                        final customColors = context.customColors;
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
                                Icons.mail_outline_rounded,
                                size: 40,
                                color: customColors.textMuted,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                controller.errorMessage.value ??
                                    'No invitations yet',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  color: theme.colorScheme.onSurface,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Events you are invited to will appear here once your host sends an invite.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  color: customColors.textMuted,
                                  fontSize: 13,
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
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final invitation = items[index];
                          return GuestInvitationCard(
                            invitation: invitation,
                            onViewEvent: () => Get.toNamed(
                              AppEndpoints.guestEventDetail,
                              arguments: invitation,
                            ),
                          );
                        },
                      );
                    }),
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
