import 'dart:async';

import 'package:app/constants/app_colors.dart';
import 'package:app/constants/app_endpoints.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

/// Splash screen displayed when the app starts.
/// Shows a placeholder "Mehfil" title and a circular progress indicator.
/// After a 3‑second delay it navigates to the welcome screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _navigationTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Get.offAllNamed(AppEndpoints.welcome);
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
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
              SizedBox(height: 56),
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
              SizedBox(height: 12),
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
