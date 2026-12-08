import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../constants/app_endpoints.dart';
import '../../controllers/auth_controller.dart';
import '../../theme/app_theme.dart';
import 'widgets/auth_card.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/custom_button.dart';
import 'widgets/otp_input_row.dart';

class HostOtpView extends StatefulWidget {
  const HostOtpView({super.key});

  @override
  State<HostOtpView> createState() => _HostOtpViewState();
}

class _HostOtpViewState extends State<HostOtpView> {
  String _enteredOtp = '';

  void _verify(ThemeData theme) {
    if (_enteredOtp.trim().length < 6) {
      Get.snackbar(
        'Incomplete Code',
        'Please enter all 6 digits of the verification code.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: theme.colorScheme.error,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      );
      return;
    }

    final authController = Get.find<AuthController>();
    final verified = authController.verifyHostOtp(_enteredOtp);
    if (!verified) {
      Get.snackbar(
        'Invalid Code',
        'The verification code does not match. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: theme.colorScheme.error,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      );
      return;
    }

    Get.snackbar(
      'Success',
      'Verification complete! Please log in with your credentials.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: theme.colorScheme.primary,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    );
    Future.delayed(const Duration(milliseconds: 900), () {
      Get.offAllNamed(AppEndpoints.hostLogin);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = context.customColors;
    final authController = Get.find<AuthController>();

    return AuthScaffold(
      badgeText: 'HOST PANEL',
      subtitle: 'Enter the 6-digit code we sent you.',
      title: 'Verify your login',
      body: AuthCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 4),
            OtpInputRow(
              length: 6,
              onChanged: (code) => _enteredOtp = code,
              onCompleted: (code) => _enteredOtp = code,
            ),
            const SizedBox(height: 22),
            CustomButton(
              text: 'Verify',
              onPressed: () => _verify(theme),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Didn't get it? ",
                  style: GoogleFonts.poppins(
                    color: customColors.textMuted,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    final newOtp = authController.resendOtp();
                    Get.snackbar(
                      'Code Resent',
                      'Your new 6-digit verification code is $newOtp',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: theme.colorScheme.secondary,
                      colorText: Colors.white,
                      margin: const EdgeInsets.all(16),
                      duration: const Duration(seconds: 5),
                    );
                  },
                  child: Text(
                    'Resend code',
                    style: GoogleFonts.poppins(
                      color: theme.colorScheme.primary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                      decorationColor: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
      footerContent: Center(
        child: Text(
          'Your account opens only after verification.',
          style: GoogleFonts.poppins(
            color: customColors.textMuted,
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
