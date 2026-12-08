import 'package:app/views/main_screen.dart';
import 'package:get/get.dart';

import 'app_endpoints.dart';
import 'user_roles.dart';
import '../views/auth/welcome_view.dart';
import '../views/auth/host_login_view.dart';
import '../views/auth/host_signup_view.dart';
import '../views/auth/host_otp_view.dart';
import '../views/auth/guest_signin_view.dart';
import '../models/location_selection.dart';
import '../views/host/events/create_event_view.dart';
import '../views/host/events/location_picker_view.dart';
import '../views/host/events/manage_event_view.dart';
import '../views/guest/events/guest_event_detail_view.dart';
import '../views/host/invitation/invitation_preview_view.dart';
import '../views/host/invitation/invitation_editor_view.dart';
import '../views/host/invitation/invitation_edit_text_view.dart';
import '../views/host/invitation/invitation_style_view.dart';
import '../views/host/invitation/invitation_send_view.dart';
import '../views/settings/profile/profile_edit_screen.dart';
import '../views/settings/notifications/notification_settings_screen.dart';
import '../views/settings/password/change_password_screen.dart';
import '../splash_screen.dart';

UserRole _roleArgument() {
  final arguments = Get.arguments;
  return arguments is UserRole ? arguments : UserRole.guest;
}

class AppPages {
  AppPages._();

  static const String initial = AppEndpoints.splashScreen;
  // static const String afterSplash = AppEndpoints.hostLogin;

  static final List<GetPage> routes = [
    GetPage(
      name: AppEndpoints.splashScreen,
      page: () => const SplashScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppEndpoints.welcome,
      page: () => const WelcomeView(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppEndpoints.hostLogin,
      page: () => const HostLoginView(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppEndpoints.hostSignup,
      page: () => HostSignupView(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppEndpoints.hostOtp,
      page: () => const HostOtpView(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppEndpoints.guestSignin,
      page: () => const GuestSigninView(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppEndpoints.createEvent,
      page: () => const CreateEventView(),
      transition: Transition.rightToLeft,
    ),
    GetPage<LocationSelection>(
      name: AppEndpoints.locationPicker,
      page: () => const LocationPickerView(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppEndpoints.manageEvent,
      page: () => const ManageEventView(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppEndpoints.guestEventDetail,
      page: () => const GuestEventDetailView(),
      transition: Transition.rightToLeft,
    ),
    GetPage(name: AppEndpoints.mainScreen, page: () => MainScreen()),

    GetPage(
      name: AppEndpoints.settingsProfile,
      page: () => ProfileEditScreen(role: _roleArgument()),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppEndpoints.settingsNotifications,
      page: () => NotificationSettingsScreen(role: _roleArgument()),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppEndpoints.settingsPassword,
      page: () => ChangePasswordScreen(role: _roleArgument()),
      transition: Transition.rightToLeft,
    ),

    GetPage(
      name: AppEndpoints.invitationPreview,
      page: () => const InvitationPreviewView(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppEndpoints.invitationEditor,
      page: () => const InvitationEditorView(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppEndpoints.invitationEditText,
      page: () => const InvitationEditTextView(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppEndpoints.invitationStyle,
      page: () => const InvitationStyleView(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppEndpoints.invitationSend,
      page: () => const InvitationSendView(),
      transition: Transition.rightToLeft,
    ),
  ];
}
