import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../constants/user_roles.dart';
import '../../../controllers/auth_controller.dart';
import '../../../theme/app_theme.dart';
import '../../auth/widgets/auth_card.dart';
import '../../auth/widgets/custom_button.dart';
import '../../auth/widgets/custom_text_field.dart';
import '../../widgets/role_header.dart';

/// UI-only change-password screen.
class ChangePasswordScreen extends StatefulWidget {
  final UserRole role;

  const ChangePasswordScreen({super.key, required this.role});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _currentController = TextEditingController();
  final TextEditingController _newController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _isSubmitting = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  String? _newPasswordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'This field is required';
    }
    if (value.length < 6) {
      return 'Use at least 6 characters';
    }
    return null;
  }

  String? _confirmValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'This field is required';
    }
    if (value != _newController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final theme = Theme.of(context);
    setState(() => _isSubmitting = true);

    if (Get.isRegistered<AuthController>()) {
      final error = await Get.find<AuthController>().changePassword(
        role: widget.role,
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );
      if (!mounted) return;
      setState(() => _isSubmitting = false);

      if (error != null) {
        Get.snackbar(
          'Password Error',
          error,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: theme.colorScheme.error,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        );
        return;
      }
    } else {
      setState(() => _isSubmitting = false);
    }

    _currentController.clear();
    _newController.clear();
    _confirmController.clear();

    Get.back();
    Get.snackbar(
      'Password updated',
      'Your password has been changed.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: theme.colorScheme.primary,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = context.customColors;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Column(
        children: [
          RoleHeader(
            role: widget.role,
            subtitle: 'Security',
            title: 'Change password',
            showBackButton: true,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                24,
                20,
                MediaQuery.paddingOf(context).bottom + 28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Keep your account secure',
                    style: GoogleFonts.poppins(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Use at least 8 characters for your new password.',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: customColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 18),
                  AuthCard(
                    margin: EdgeInsets.zero,
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomTextField(
                            label: 'Current Password',
                            hint: 'Enter current password',
                            controller: _currentController,
                            isPassword: true,
                            textInputAction: TextInputAction.next,
                            validator: _requiredValidator,
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            label: 'New Password',
                            hint: 'Enter new password',
                            controller: _newController,
                            isPassword: true,
                            textInputAction: TextInputAction.next,
                            validator: _newPasswordValidator,
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            label: 'Confirm New Password',
                            hint: 'Re-enter new password',
                            controller: _confirmController,
                            isPassword: true,
                            textInputAction: TextInputAction.done,
                            validator: _confirmValidator,
                          ),
                          const SizedBox(height: 26),
                          CustomButton(
                            text: 'Update Password',
                            isLoading: _isSubmitting,
                            onPressed: _submit,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
