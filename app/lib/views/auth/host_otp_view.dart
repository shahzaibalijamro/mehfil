import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../constants/app_endpoints.dart';
import '../../constants/user_roles.dart';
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
  bool _isVerifying = false;
  bool _isResending = false;

  Future<void> _verify(ThemeData theme) async {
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

    setState(() => _isVerifying = true);
    final authController = Get.find<AuthController>();
    final error = await authController.verifyHostOtp(_enteredOtp);
    if (!mounted) return;
    setState(() => _isVerifying = false);

    if (error != null) {
      Get.snackbar(
        'Verification Failed',
        error,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: theme.colorScheme.error,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      );
      return;
    }

    Get.snackbar(
      'Welcome to Mehfil!',
      'Email verified. Logging you in...',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: theme.colorScheme.primary,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    );
    Get.offAllNamed(AppEndpoints.mainScreen, arguments: UserRole.host);
  }

  Future<void> _resend(ThemeData theme) async {
    if (_isResending) return;
    setState(() => _isResending = true);
    final error = await Get.find<AuthController>().resendOtp();
    if (!mounted) return;
    setState(() => _isResending = false);

    Get.snackbar(
      error != null ? 'Resend Failed' : 'Code Resent',
      error ?? 'A new 6-digit verification code has been sent to your email.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor:
          error != null ? theme.colorScheme.error : theme.colorScheme.secondary,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = context.customColors;

    return AuthScaffold(
      badgeText: 'HOST PANEL',
      subtitle: 'Enter the 6-digit code we sent to your email.',
      title: 'Verify your email',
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
              text: 'Verify & Continue',
              isLoading: _isVerifying,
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
                  onTap: _isResending ? null : () => _resend(theme),
                  child: Text(
                    _isResending ? 'Sending...' : 'Resend code',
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
          'Your account opens immediately after verification.',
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
