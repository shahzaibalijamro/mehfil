import 'package:app/constants/user_roles.dart';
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
import 'widgets/role_switch_button.dart';

class HostLoginView extends StatefulWidget {
  const HostLoginView({super.key});

  @override
  State<HostLoginView> createState() => _HostLoginViewState();
}

class _HostLoginViewState extends State<HostLoginView> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = context.customColors;

    return AuthScaffold(
      badgeText: 'HOST PANEL',
      subtitle: 'Plan and manage your events.',
      title: 'Log in',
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
              textInputAction: TextInputAction.next,
              controller: _passwordController,
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Get.snackbar(
                    'Password Reset',
                    'Password reset instructions sent to your email.',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: theme.colorScheme.secondary,
                    colorText: Colors.white,
                    margin: const EdgeInsets.all(16),
                  );
                },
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
              text: 'Log in',
              onPressed: () {
                final email = _emailController.text.trim();
                final password = _passwordController.text;

                if (email.isEmpty || password.isEmpty) {
                  Get.snackbar(
                    'Login Required',
                    'Please enter your email and password.',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: theme.colorScheme.error,
                    colorText: Colors.white,
                    margin: const EdgeInsets.all(16),
                    duration: const Duration(seconds: 2),
                  );
                  return;
                }

                final error = Get.find<AuthController>().loginHost(
                  email: email,
                  password: password,
                );
                if (error != null) {
                  Get.snackbar(
                    'Login Failed',
                    error,
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: theme.colorScheme.error,
                    colorText: Colors.white,
                    margin: const EdgeInsets.all(16),
                    duration: const Duration(seconds: 2),
                  );
                  return;
                }

                Get.snackbar(
                  'Host Logged In',
                  'Welcome back to Host Panel!',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: theme.colorScheme.primary,
                  colorText: Colors.white,
                  margin: const EdgeInsets.all(16),
                  duration: const Duration(seconds: 2),
                );
                Future.delayed(const Duration(milliseconds: 500), () {
                  Get.offAllNamed(
                    AppEndpoints.mainScreen,
                    arguments: UserRole.host,
                  );
                });
              },
            ),
            const SizedBox(height: 8),
            RoleSwitchButton(
              text: 'Switch to Guest Signin',
              onPressed: () {
                Get.toNamed(AppEndpoints.guestSignin);
              },
            ),
          ],
        ),
      ),
      footerContent: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Don't have an account? ",
            style: GoogleFonts.poppins(
              color: customColors.textMuted,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1,
            ),
          ),
          GestureDetector(
            onTap: () {
              Get.toNamed(AppEndpoints.hostSignup);
            },
            child: Text(
              'Sign up',
              style: GoogleFonts.poppins(
                color: theme.colorScheme.primary,
                fontSize: 14,
                height: 1,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
                decorationColor: theme.colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
