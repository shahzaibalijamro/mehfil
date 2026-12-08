import 'dart:convert';

import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/apis.dart';
import '../constants/app_endpoints.dart';
import '../constants/user_roles.dart';
import '../services/api_client.dart';
import '../services/cloudinary_upload_service.dart';
import 'event_controller.dart';
import 'guest_book_controller.dart';
import 'guest_home_controller.dart';

class AppUser {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String dateOfBirth;
  final String gender;
  final UserRole role;
  final String? avatarUrl;
  final String? avatarPublicId;
  final bool eventReminders;
  final bool invitationUpdates;
  final bool guestRsvps;
  final bool announcements;

  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone = '',
    this.dateOfBirth = '',
    this.gender = 'Male',
    required this.role,
    this.avatarUrl,
    this.avatarPublicId,
    this.eventReminders = true,
    this.invitationUpdates = true,
    this.guestRsvps = true,
    this.announcements = false,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final rawRole = (json['role'] as String?)?.toLowerCase();
    final role = rawRole == 'host' ? UserRole.host : UserRole.guest;

    final avatar = json['avatar'];
    String? avatarUrl;
    String? avatarPublicId;
    if (avatar is Map<String, dynamic>) {
      avatarUrl = avatar['url'] as String?;
      avatarPublicId = avatar['publicId'] as String?;
    }

    final notifications = json['notifications'];
    final notifMap = notifications is Map<String, dynamic>
        ? notifications
        : const <String, dynamic>{};

    return AppUser(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      fullName: (json['name'] ?? json['fullName'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      dateOfBirth: (json['dateOfBirth'] ?? '').toString(),
      gender: (json['gender'] ?? 'Male').toString(),
      role: role,
      avatarUrl: avatarUrl,
      avatarPublicId: avatarPublicId,
      eventReminders: notifMap['eventReminders'] as bool? ?? true,
      invitationUpdates: notifMap['invitationUpdates'] as bool? ?? true,
      guestRsvps: notifMap['guestRsvps'] as bool? ?? true,
      announcements: notifMap['announcements'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': fullName,
    'email': email,
    'phone': phone,
    'dateOfBirth': dateOfBirth,
    'gender': gender,
    'role': role.isHost ? 'host' : 'guest',
    if (avatarUrl != null && avatarPublicId != null)
      'avatar': {'url': avatarUrl, 'publicId': avatarPublicId},
    'notifications': {
      'eventReminders': eventReminders,
      'invitationUpdates': invitationUpdates,
      'guestRsvps': guestRsvps,
      'announcements': announcements,
    },
  };

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return role.initials;
    }
    if (parts.length == 1) {
      final word = parts.first;
      return word.length >= 2
          ? word.substring(0, 2).toUpperCase()
          : word[0].toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  AppUser copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? dateOfBirth,
    String? gender,
    UserRole? role,
    String? avatarUrl,
    String? avatarPublicId,
    bool clearAvatar = false,
    bool? eventReminders,
    bool? invitationUpdates,
    bool? guestRsvps,
    bool? announcements,
  }) {
    return AppUser(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      role: role ?? this.role,
      avatarUrl: clearAvatar ? null : (avatarUrl ?? this.avatarUrl),
      avatarPublicId: clearAvatar
          ? null
          : (avatarPublicId ?? this.avatarPublicId),
      eventReminders: eventReminders ?? this.eventReminders,
      invitationUpdates: invitationUpdates ?? this.invitationUpdates,
      guestRsvps: guestRsvps ?? this.guestRsvps,
      announcements: announcements ?? this.announcements,
    );
  }
}

class AuthController extends GetxController {
  static const String _kAccessToken = 'mehfil_access_token';
  static const String _kRefreshToken = 'mehfil_refresh_token';
  static const String _kUserJson = 'mehfil_user_json';

  final Rxn<AppUser> registeredHost = Rxn<AppUser>();
  final Rxn<AppUser> activeGuest = Rxn<AppUser>();
  final RxBool isHostLoggedIn = false.obs;

  String? _pendingHostEmail;
  String? get pendingHostEmail => _pendingHostEmail;

  AppUser? get currentHost =>
      isHostLoggedIn.value ? registeredHost.value : null;
  AppUser? get currentGuest => activeGuest.value;

  @override
  void onInit() {
    super.onInit();
    ApiClient.instance.onTokensRefreshed = (accessToken, refreshToken) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kAccessToken, accessToken);
      await prefs.setString(_kRefreshToken, refreshToken);
    };
    ApiClient.instance.onSessionExpired = () async {
      await _clearSessionData();
      if (Get.currentRoute != AppEndpoints.welcome &&
          Get.currentRoute != AppEndpoints.hostLogin &&
          Get.currentRoute != AppEndpoints.guestSignin) {
        Get.offAllNamed(AppEndpoints.welcome);
      }
    };
  }

  AppUser? userForRole(UserRole role) =>
      role.isHost ? (currentHost ?? registeredHost.value) : currentGuest;

  String displayNameFor(UserRole role) {
    final user = userForRole(role);
    if (user != null && user.fullName.trim().isNotEmpty) {
      return user.fullName;
    }
    return role.displayName;
  }

  String emailFor(UserRole role) {
    final user = userForRole(role);
    if (user != null && user.email.trim().isNotEmpty) {
      return user.email;
    }
    return role.email;
  }

  String initialsFor(UserRole role) {
    final user = userForRole(role);
    if (user != null) {
      return user.initials;
    }
    return role.initials;
  }

  String? avatarUrlFor(UserRole role) => userForRole(role)?.avatarUrl;

  String get registeredHostName {
    final host = registeredHost.value;
    if (host != null && host.fullName.trim().isNotEmpty) {
      return host.fullName;
    }
    return 'Mehfil Host';
  }

  Future<UserRole?> restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString(_kAccessToken);
      final refreshToken = prefs.getString(_kRefreshToken);
      final userJson = prefs.getString(_kUserJson);

      if (accessToken == null ||
          accessToken.isEmpty ||
          refreshToken == null ||
          refreshToken.isEmpty ||
          userJson == null) {
        return null;
      }

      ApiClient.instance.setTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );

      final cachedUser = AppUser.fromJson(
        jsonDecode(userJson) as Map<String, dynamic>,
      );
      _applyAuthenticatedUser(cachedUser);

      try {
        final res = await ApiClient.instance.get(APIENDPOINTS.usersMe);
        final data = res['data'] as Map<String, dynamic>?;
        final userMap = data?['user'] as Map<String, dynamic>?;
        if (userMap != null) {
          final freshUser = AppUser.fromJson(userMap);
          _applyAuthenticatedUser(freshUser);
          await prefs.setString(_kUserJson, jsonEncode(freshUser.toJson()));
          return freshUser.role;
        }
      } on ApiException catch (e) {
        if (e.statusCode == 401) {
          await _clearSessionData();
          return null;
        }
        // Keep cached session if server/network is temporarily unreachable
      }

      return cachedUser.role;
    } catch (_) {
      return null;
    }
  }

  void _applyAuthenticatedUser(AppUser user) {
    if (user.role.isHost) {
      registeredHost.value = user;
      isHostLoggedIn.value = true;
      activeGuest.value = null;
    } else {
      activeGuest.value = user;
      isHostLoggedIn.value = false;
      registeredHost.value = null;
    }
  }

  Future<void> _persistSession({
    required AppUser user,
    required String accessToken,
    required String refreshToken,
  }) async {
    ApiClient.instance.setTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
    _applyAuthenticatedUser(user);

    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setString(_kAccessToken, accessToken),
      prefs.setString(_kRefreshToken, refreshToken),
      prefs.setString(_kUserJson, jsonEncode(user.toJson())),
    ]);
  }

  Future<void> _persistUpdatedUser(AppUser user) async {
    _applyAuthenticatedUser(user);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserJson, jsonEncode(user.toJson()));
  }

  Future<void> _clearSessionData() async {
    ApiClient.instance.clearTokens();
    isHostLoggedIn.value = false;
    registeredHost.value = null;
    activeGuest.value = null;

    if (Get.isRegistered<EventController>()) {
      Get.find<EventController>().clearAll();
    }
    if (Get.isRegistered<GuestBookController>()) {
      Get.find<GuestBookController>().clearAll();
    }
    if (Get.isRegistered<GuestHomeController>()) {
      Get.find<GuestHomeController>().clearAll();
    }

    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.remove(_kAccessToken),
      prefs.remove(_kRefreshToken),
      prefs.remove(_kUserJson),
    ]);
  }

  Future<String?> startHostSignup({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final cleanEmail = email.trim().toLowerCase();
      await ApiClient.instance.post(
        APIENDPOINTS.signup,
        requiresAuth: false,
        body: {
          'name': fullName.trim(),
          'email': cleanEmail,
          'password': password,
          'role': 'host',
        },
      );
      _pendingHostEmail = cleanEmail;
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to start signup. Please try again.';
    }
  }

  Future<String?> resendOtp({String? email, String purpose = 'signup'}) async {
    final targetEmail = (email ?? _pendingHostEmail ?? '').trim().toLowerCase();
    if (targetEmail.isEmpty) {
      return 'No pending email found. Please try signing up again.';
    }
    try {
      await ApiClient.instance.post(
        APIENDPOINTS.resendOtp,
        requiresAuth: false,
        body: {'email': targetEmail, 'purpose': purpose},
      );
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to resend code. Please try again.';
    }
  }

  Future<String?> verifyHostOtp(String enteredOtp) async {
    final email = _pendingHostEmail;
    if (email == null || email.isEmpty) {
      return 'No pending signup session found. Please sign up again.';
    }
    try {
      final res = await ApiClient.instance.post(
        APIENDPOINTS.verifyOtp,
        requiresAuth: false,
        body: {'email': email, 'otp': enteredOtp.trim()},
      );

      final data = res['data'] as Map<String, dynamic>?;
      final userMap = data?['user'] as Map<String, dynamic>?;
      final accessToken = data?['accessToken'] as String?;
      final refreshToken = data?['refreshToken'] as String?;

      if (userMap == null || accessToken == null || refreshToken == null) {
        return 'Unexpected server response during verification.';
      }

      final user = AppUser.fromJson(userMap);
      await _persistSession(
        user: user,
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
      _pendingHostEmail = null;
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Verification failed. Please try again.';
    }
  }

  Future<String?> loginHost({required String email, required String password}) {
    return _loginWithRole(
      email: email,
      password: password,
      expectedRole: 'host',
    );
  }

  Future<String?> loginGuest({
    required String email,
    required String password,
  }) {
    return _loginWithRole(
      email: email,
      password: password,
      expectedRole: 'guest',
    );
  }

  Future<String?> _loginWithRole({
    required String email,
    required String password,
    required String expectedRole,
  }) async {
    try {
      final res = await ApiClient.instance.post(
        APIENDPOINTS.login,
        requiresAuth: false,
        body: {
          'email': email.trim().toLowerCase(),
          'password': password,
          'role': expectedRole,
        },
      );

      final data = res['data'] as Map<String, dynamic>?;
      final userMap = data?['user'] as Map<String, dynamic>?;
      final accessToken = data?['accessToken'] as String?;
      final refreshToken = data?['refreshToken'] as String?;

      if (userMap == null || accessToken == null || refreshToken == null) {
        return 'Unexpected login response from server.';
      }

      final user = AppUser.fromJson(userMap);
      await _persistSession(
        user: user,
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Login failed. Please try again.';
    }
  }

  Future<String?> forgotPassword({required String email}) async {
    try {
      await ApiClient.instance.post(
        APIENDPOINTS.forgotPassword,
        requiresAuth: false,
        body: {'email': email.trim().toLowerCase()},
      );
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Failed to send reset code.';
    }
  }

  Future<String?> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    try {
      await ApiClient.instance.post(
        APIENDPOINTS.resetPassword,
        requiresAuth: false,
        body: {
          'email': email.trim().toLowerCase(),
          'otp': otp.trim(),
          'newPassword': newPassword,
        },
      );
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Failed to reset password.';
    }
  }

  Future<void> logout(UserRole role) async {
    try {
      final refreshToken = ApiClient.instance.refreshToken;
      if (ApiClient.instance.hasTokens) {
        await ApiClient.instance.post(
          APIENDPOINTS.logout,
          body: {'refreshToken': ?refreshToken},
        );
      }
    } catch (_) {
      // Clear local session even if server call fails
    } finally {
      await _clearSessionData();
    }
  }

  Future<String?> updateProfile({
    required UserRole role,
    required String fullName,
    required String email,
    required String phone,
    required String dateOfBirth,
    required String gender,
  }) async {
    try {
      final res = await ApiClient.instance.patch(
        APIENDPOINTS.usersMe,
        body: {
          'name': fullName.trim(),
          'email': email.trim().toLowerCase(),
          'phone': phone.trim(),
          'dateOfBirth': dateOfBirth.trim(),
          'gender': gender,
        },
      );
      final data = res['data'] as Map<String, dynamic>?;
      final userMap = data?['user'] as Map<String, dynamic>?;
      if (userMap != null) {
        await _persistUpdatedUser(AppUser.fromJson(userMap));
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not update profile.';
    }
  }

  Future<String?> uploadAvatar(XFile file) async {
    try {
      final uploaded = await CloudinaryUploadService.uploadImage(
        file: file,
        purpose: 'avatar',
      );
      final res = await ApiClient.instance.patch(
        APIENDPOINTS.usersMeAvatar,
        body: uploaded.toJson(),
      );
      final data = res['data'] as Map<String, dynamic>?;
      final userMap = data?['user'] as Map<String, dynamic>?;
      if (userMap != null) {
        await _persistUpdatedUser(AppUser.fromJson(userMap));
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not upload avatar.';
    }
  }

  Future<String?> removeAvatar() async {
    try {
      final res = await ApiClient.instance.delete(APIENDPOINTS.usersMeAvatar);
      final data = res['data'] as Map<String, dynamic>?;
      final userMap = data?['user'] as Map<String, dynamic>?;
      if (userMap != null) {
        await _persistUpdatedUser(AppUser.fromJson(userMap));
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not remove avatar.';
    }
  }

  Future<String?> changePassword({
    required UserRole role,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await ApiClient.instance.patch(
        APIENDPOINTS.usersMePassword,
        body: {'currentPassword': currentPassword, 'newPassword': newPassword},
      );
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not change password.';
    }
  }

  Future<String?> updateNotifications({
    required UserRole role,
    bool? eventReminders,
    bool? invitationUpdates,
    bool? guestRsvps,
    bool? announcements,
  }) async {
    final user = userForRole(role);
    if (user == null) return 'No active account found.';

    final optimistic = user.copyWith(
      eventReminders: eventReminders,
      invitationUpdates: invitationUpdates,
      guestRsvps: guestRsvps,
      announcements: announcements,
    );
    _applyAuthenticatedUser(optimistic);

    try {
      final res = await ApiClient.instance.patch(
        APIENDPOINTS.usersMeNotifications,
        body: {
          'eventReminders': ?eventReminders,
          'invitationUpdates': ?invitationUpdates,
          'guestRsvps': ?guestRsvps,
          'announcements': ?announcements,
        },
      );
      final data = res['data'] as Map<String, dynamic>?;
      final userMap = data?['user'] as Map<String, dynamic>?;
      if (userMap != null) {
        await _persistUpdatedUser(AppUser.fromJson(userMap));
      }
      return null;
    } on ApiException catch (e) {
      _applyAuthenticatedUser(user);
      return e.message;
    } catch (_) {
      _applyAuthenticatedUser(user);
      return 'Could not update notification preferences.';
    }
  }
}
