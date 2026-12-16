import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../controllers/auth_controller.dart';
import '../../../theme/app_theme.dart';
import 'custom_button.dart';
import 'custom_text_field.dart';

class ForgotPasswordSheet extends StatefulWidget {
  final String initialEmail;

  const ForgotPasswordSheet({super.key, this.initialEmail = ''});

  static void show(BuildContext context, {String initialEmail = ''}) {
    Get.bottomSheet(
      ForgotPasswordSheet(initialEmail: initialEmail),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  State<ForgotPasswordSheet> createState() => _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends State<ForgotPasswordSheet> {
  late final TextEditingController _emailController;
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _codeSent = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _showMessage(ThemeData theme, String title, String message, bool isError) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: isError ? theme.colorScheme.error : theme.colorScheme.primary,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    );
  }

  Future<void> _sendCode(ThemeData theme) async {
    final email = _emailController.text.trim();
    if (!GetUtils.isEmail(email)) {
      _showMessage(theme, 'Invalid Email', 'Please enter a valid email address.', true);
      return;
    }

    setState(() => _isLoading = true);
    final error = await Get.find<AuthController>().forgotPassword(email: email);
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      _showMessage(theme, 'Request Failed', error, true);
      return;
    }

    setState(() => _codeSent = true);
    _showMessage(
      theme,
      'Reset Code Sent',
      'If an account exists for $email, check your inbox for the 6-digit code.',
      false,
    );
  }

  Future<void> _resetPassword(ThemeData theme) async {
    final email = _emailController.text.trim();
    final otp = _otpController.text.trim();
    final newPassword = _passwordController.text;
    final confirm = _confirmController.text;

    if (otp.length != 6) {
      _showMessage(theme, 'Invalid Code', 'Please enter the 6-digit code.', true);
      return;
    }
    if (newPassword.length < 6) {
      _showMessage(theme, 'Weak Password', 'Password must be at least 6 characters.', true);
      return;
    }
    if (newPassword != confirm) {
      _showMessage(theme, 'Mismatch', 'Passwords do not match.', true);
      return;
    }

    setState(() => _isLoading = true);
    final error = await Get.find<AuthController>().resetPassword(
      email: email,
      otp: otp,
      newPassword: newPassword,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      _showMessage(theme, 'Reset Failed', error, true);
      return;
    }

    Get.back();
    _showMessage(
      theme,
      'Password Reset',
      'Your password has been updated. Please sign in.',
      false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = context.customColors;

    return Container(
      padding: EdgeInsets.only(
        left: 22,
        right: 22,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: customColors.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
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
              _codeSent ? 'Enter Reset Code' : 'Reset Password',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _codeSent
                  ? 'Enter the 6-digit code sent to your email and choose a new password.'
                  : 'We will send a 6-digit verification code to your email.',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: customColors.textMuted,
              ),
            ),
            const SizedBox(height: 18),
            CustomTextField(
              label: 'Email',
              hint: 'name@email.com',
              keyboardType: TextInputType.emailAddress,
              readOnly: _codeSent,
              controller: _emailController,
            ),
            if (_codeSent) ...[
              const SizedBox(height: 14),
              CustomTextField(
                label: '6-Digit Code',
                hint: '123456',
                keyboardType: TextInputType.number,
                controller: _otpController,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                label: 'New Password',
                hint: '••••••••',
                isPassword: true,
                controller: _passwordController,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                label: 'Confirm New Password',
                hint: '••••••••',
                isPassword: true,
                controller: _confirmController,
              ),
            ],
            const SizedBox(height: 22),
            CustomButton(
              text: _codeSent ? 'Reset Password' : 'Send Reset Code',
              isLoading: _isLoading,
              onPressed: () =>
                  _codeSent ? _resetPassword(theme) : _sendCode(theme),
            ),
            if (_codeSent) ...[
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: _isLoading
                      ? null
                      : () async {
                          setState(() => _isLoading = true);
                          final err = await Get.find<AuthController>().resendOtp(
                            email: _emailController.text.trim(),
                            purpose: 'password_reset',
                          );
                          if (!mounted) return;
                          setState(() => _isLoading = false);
                          _showMessage(
                            theme,
                            err != null ? 'Resend Failed' : 'Code Resent',
                            err ?? 'A new 6-digit code was sent to your email.',
                            err != null,
                          );
                        },
                  child: Text(
                    'Resend code',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
