import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../constants/user_roles.dart';
import '../../../controllers/auth_controller.dart';
import '../../../controllers/event_controller.dart';
import '../../../theme/app_theme.dart';
import '../../auth/widgets/auth_card.dart';
import '../../auth/widgets/custom_button.dart';
import '../../auth/widgets/custom_text_field.dart';
import '../../widgets/role_header.dart';

/// Profile editing screen, opened from the Settings menu.
class ProfileEditScreen extends StatefulWidget {
  final UserRole role;

  const ProfileEditScreen({super.key, required this.role});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController nameController = TextEditingController();
  late final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController dobController = TextEditingController();

  String? selectedGender = 'Male';
  bool _isSaving = false;
  bool _isUploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    final user = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>().userForRole(widget.role)
        : null;
    nameController.text = user?.fullName ?? widget.role.displayName;
    emailController.text = user?.email ?? widget.role.email;
    phoneController.text = user?.phone ?? '';
    dobController.text = user?.dateOfBirth ?? '';
    if (user != null && user.gender.isNotEmpty) {
      selectedGender = user.gender;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    dobController.dispose();
    super.dispose();
  }

  Future<void> selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      setState(() {
        dobController.text = '${date.day}/${date.month}/${date.year}';
      });
    }
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  Future<void> _pickAndUploadAvatar() async {
    if (_isUploadingAvatar || !Get.isRegistered<AuthController>()) return;
    final theme = Theme.of(context);

    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;

    setState(() => _isUploadingAvatar = true);
    final error = await Get.find<AuthController>().uploadAvatar(picked);
    if (!mounted) return;
    setState(() => _isUploadingAvatar = false);

    Get.snackbar(
      error != null ? 'Upload Failed' : 'Photo Updated',
      error ?? 'Your profile picture has been updated.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: error != null
          ? theme.colorScheme.error
          : theme.colorScheme.primary,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> _removeAvatar() async {
    if (_isUploadingAvatar || !Get.isRegistered<AuthController>()) return;
    final theme = Theme.of(context);

    setState(() => _isUploadingAvatar = true);
    final error = await Get.find<AuthController>().removeAvatar();
    if (!mounted) return;
    setState(() => _isUploadingAvatar = false);

    Get.snackbar(
      error != null ? 'Remove Failed' : 'Photo Removed',
      error ?? 'Your profile picture has been removed.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: error != null
          ? theme.colorScheme.error
          : theme.colorScheme.secondary,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final theme = Theme.of(context);
    setState(() => _isSaving = true);

    String? error;
    if (Get.isRegistered<AuthController>()) {
      error = await Get.find<AuthController>().updateProfile(
        role: widget.role,
        fullName: nameController.text,
        email: emailController.text,
        phone: phoneController.text,
        dateOfBirth: dobController.text,
        gender: selectedGender ?? 'Male',
      );
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (error != null) {
      Get.snackbar(
        'Update Failed',
        error,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: theme.colorScheme.error,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      );
      return;
    }

    if (widget.role.isHost && Get.isRegistered<EventController>()) {
      Get.find<EventController>().updateHostNameForEvents(nameController.text);
    }

    Get.back();
    Get.snackbar(
      'Profile updated',
      'Your changes have been saved.',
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
            subtitle: 'Profile',
            title: 'Manage profile',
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
                children: [
                  _buildProfileHeader(context),
                  const SizedBox(height: 26),
                  AuthCard(
                    margin: EdgeInsets.zero,
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Personal Information',
                            style: GoogleFonts.poppins(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Update your personal details below.',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              color: customColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 22),
                          CustomTextField(
                            label: 'Full Name',
                            hint: 'Enter your full name',
                            controller: nameController,
                            prefixIcon: Icons.person_outline_rounded,
                            textInputAction: TextInputAction.next,
                            validator: _requiredValidator,
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            label: 'Email Address',
                            hint: 'Enter your email',
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            prefixIcon: Icons.email_outlined,
                            textInputAction: TextInputAction.next,
                            validator: _requiredValidator,
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            label: 'Phone Number',
                            hint: 'Enter your phone number',
                            controller: phoneController,
                            keyboardType: TextInputType.phone,
                            prefixIcon: Icons.phone_outlined,
                            textInputAction: TextInputAction.next,
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            label: 'Date of Birth',
                            hint: 'Select your date of birth',
                            controller: dobController,
                            prefixIcon: Icons.calendar_month_outlined,
                            readOnly: true,
                            onTap: selectDate,
                            suffixIcon: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: customColors.textMuted,
                              size: 20,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Gender',
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 7),
                          DropdownButtonFormField<String>(
                            initialValue: selectedGender,
                            isExpanded: true,
                            dropdownColor: customColors.cardBackground,
                            style: GoogleFonts.poppins(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onSurface,
                            ),
                            decoration: const InputDecoration(),
                            items: const [
                              DropdownMenuItem(
                                value: 'Male',
                                child: Text('Male'),
                              ),
                              DropdownMenuItem(
                                value: 'Female',
                                child: Text('Female'),
                              ),
                              DropdownMenuItem(
                                value: 'Other',
                                child: Text('Other'),
                              ),
                              DropdownMenuItem(
                                value: 'Prefer not to say',
                                child: Text('Prefer not to say'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                selectedGender = value;
                              });
                            },
                          ),
                          const SizedBox(height: 26),
                          CustomButton(
                            text: 'Save Changes',
                            isLoading: _isSaving,
                            onPressed: _saveProfile,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = context.customColors;
    final hasAuth = Get.isRegistered<AuthController>();

    Widget buildAvatarContent(String? avatarUrl) {
      return Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 120,
                width: 120,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  border: Border.all(
                    color: customColors.cardBackground,
                    width: 5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: customColors.cardShadow,
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: _isUploadingAvatar
                    ? Center(
                        child: CircularProgressIndicator(
                          color: theme.colorScheme.primary,
                        ),
                      )
                    : (avatarUrl != null && avatarUrl.isNotEmpty
                          ? Image.network(
                              avatarUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Icon(
                                Icons.person_rounded,
                                size: 70,
                                color: theme.colorScheme.primary,
                              ),
                            )
                          : Icon(
                              Icons.person_rounded,
                              size: 70,
                              color: theme.colorScheme.primary,
                            )),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: Material(
                  color: theme.colorScheme.primary,
                  shape: const CircleBorder(),
                  elevation: 2,
                  child: InkWell(
                    onTap: _isUploadingAvatar ? null : _pickAndUploadAvatar,
                    customBorder: const CircleBorder(),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.camera_alt_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (avatarUrl != null && avatarUrl.isNotEmpty) ...[
            const SizedBox(height: 6),
            TextButton(
              onPressed: _isUploadingAvatar ? null : _removeAvatar,
              child: Text(
                'Remove photo',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          ] else
            const SizedBox(height: 14),
          Text(
            hasAuth
                ? Get.find<AuthController>().displayNameFor(widget.role)
                : widget.role.displayName,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Manage your profile information',
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              color: customColors.textMuted,
            ),
          ),
        ],
      );
    }

    if (!hasAuth) return buildAvatarContent(null);
    return Obx(
      () => buildAvatarContent(
        Get.find<AuthController>().avatarUrlFor(widget.role),
      ),
    );
  }
}
