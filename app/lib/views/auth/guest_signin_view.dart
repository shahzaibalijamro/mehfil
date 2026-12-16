import 'package:app/constants/user_roles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../constants/app_endpoints.dart';
import '../../controllers/auth_controller.dart';
import 'widgets/auth_card.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/custom_button.dart';
import 'widgets/custom_text_field.dart';
import 'widgets/forgot_password_sheet.dart';
import 'widgets/role_switch_button.dart';

class GuestSigninView extends StatefulWidget {
  const GuestSigninView({super.key});

  @override
  State<GuestSigninView> createState() => _GuestSigninViewState();
}

class _GuestSigninViewState extends State<GuestSigninView> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isSigningIn = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitSignin(ThemeData theme) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar(
        'Sign In Required',
        'Please enter your email and password.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: theme.colorScheme.error,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      );
      return;
    }

    setState(() => _isSigningIn = true);
    final error = await Get.find<AuthController>().loginGuest(
      email: email,
      password: password,
    );
    if (!mounted) return;
    setState(() => _isSigningIn = false);

    if (error != null) {
      Get.snackbar(
        'Sign In Failed',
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
      'Guest Signed In',
      'Welcome to Guest Panel!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: theme.colorScheme.primary,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    );
    Get.offAllNamed(AppEndpoints.mainScreen, arguments: UserRole.guest);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AuthScaffold(
      badgeText: 'GUEST PANEL',
      subtitle: 'Join and experience events.',
      title: 'Guest signin',
      body: AuthCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
              textInputAction: TextInputAction.done,
              controller: _passwordController,
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => ForgotPasswordSheet.show(
                  context,
                  initialEmail: _emailController.text.trim(),
                ),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Forgot password?',
                  style: GoogleFonts.poppins(
                    color: theme.colorScheme.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    decorationColor: theme.colorScheme.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            CustomButton(
              text: 'Sign in',
              isLoading: _isSigningIn,
              onPressed: () => _submitSignin(theme),
            ),
            const SizedBox(height: 8),
            RoleSwitchButton(
              text: 'Switch to Host Login',
              onPressed: () {
                Get.toNamed(AppEndpoints.hostLogin);
              },
            ),
          ],
        ),
      ),
    );
  }
}
