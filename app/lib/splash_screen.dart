import 'dart:async';

import 'package:app/constants/app_colors.dart';
import 'package:app/constants/app_endpoints.dart';
import 'package:app/constants/user_roles.dart';
import 'package:app/controllers/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

/// Splash screen displayed when the app starts.
/// Restores any persisted user session while displaying the brand animation.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final authFuture = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>().restoreSession()
        : Future<UserRole?>.value(null);

    final results = await Future.wait<dynamic>([
      Future<void>.delayed(const Duration(seconds: 2)),
      authFuture,
    ]);

    if (!mounted) return;
    final restoredRole = results[1] as UserRole?;
    if (restoredRole != null) {
      Get.offAllNamed(AppEndpoints.mainScreen, arguments: restoredRole);
    } else {
      Get.offAllNamed(AppEndpoints.welcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: AppColors.primaryDark,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              const SizedBox(height: 56),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.yellow,
                  borderRadius: BorderRadius.circular(50),
                ),
                width: 88,
                height: 88,
                child: Center(
                  child: Text(
                    "M",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Mehfil',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1,
                ),
              ),
              Text(
                'Plan every event, beautifully.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.badgeSubtitle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
