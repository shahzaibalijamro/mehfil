import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../constants/app_endpoints.dart';
import '../../controllers/auth_controller.dart';
import '../../theme/app_theme.dart';
import 'widgets/auth_card.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/custom_button.dart';
import 'widgets/custom_text_field.dart';

class HostSignupView extends StatefulWidget {
  const HostSignupView({super.key});

  @override
  State<HostSignupView> createState() => _HostSignupViewState();
}

class _HostSignupViewState extends State<HostSignupView> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isSubmitting = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showError(ThemeData theme, String message) {
    Get.snackbar(
      'Signup Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: theme.colorScheme.error,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    );
  }

  Future<void> _submitSignup(ThemeData theme) async {
    final fullName = _fullNameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (fullName.isEmpty) {
      _showError(theme, 'Please enter your full name.');
      return;
    }
    if (!GetUtils.isEmail(email)) {
      _showError(theme, 'Please enter a valid email address.');
      return;
    }
    if (password.length < 6) {
      _showError(theme, 'Password must be at least 6 characters.');
      return;
    }
    if (password != confirmPassword) {
      _showError(theme, 'Passwords do not match.');
      return;
    }

    setState(() => _isSubmitting = true);
    final error = await Get.find<AuthController>().startHostSignup(
      fullName: fullName,
      email: email,
      password: password,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (error != null) {
      _showError(theme, error);
      return;
    }

    Get.snackbar(
      'Verification Code Sent',
      'We sent a 6-digit verification code to $email.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: theme.colorScheme.primary,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    );

    Get.toNamed(AppEndpoints.hostOtp);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = context.customColors;

    return AuthScaffold(
      badgeText: 'HOST PANEL',
      subtitle: 'Plan and manage your events.',
      title: 'Create account',
      body: AuthCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomTextField(
              label: 'Full name',
              hint: 'Your full name',
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              controller: _fullNameController,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Email',
              hint: 'name@email.com',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              controller: _emailController,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Password',
              hint: '••••••••',
              isPassword: true,
              textInputAction: TextInputAction.next,
              controller: _passwordController,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Confirm password',
              hint: '••••••••',
              isPassword: true,
              textInputAction: TextInputAction.done,
              controller: _confirmPasswordController,
            ),
            const SizedBox(height: 16),
            CustomButton(
              text: 'Sign up',
              isLoading: _isSubmitting,
              onPressed: () => _submitSignup(theme),
            ),
          ],
        ),
      ),
      footerContent: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Already have an account? ',
            style: GoogleFonts.poppins(
              color: customColors.textMuted,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1,
            ),
          ),
          GestureDetector(
            onTap: () {
              Get.toNamed(AppEndpoints.hostLogin);
            },
            child: Text(
              'Log in',
              style: GoogleFonts.poppins(
                color: theme.colorScheme.primary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
                decorationColor: theme.colorScheme.primary,
                height: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
