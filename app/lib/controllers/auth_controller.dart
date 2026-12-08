import 'dart:math';

import 'package:get/get.dart';

import '../constants/user_roles.dart';

class AppUser {
  final String id;
  final String fullName;
  final String email;
  final String password;
  final String phone;
  final String dateOfBirth;
  final String gender;
  final UserRole role;
  final bool eventReminders;
  final bool invitationUpdates;
  final bool guestRsvps;
  final bool announcements;

  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.password,
    this.phone = '',
    this.dateOfBirth = '',
    this.gender = 'Male',
    required this.role,
    this.eventReminders = true,
    this.invitationUpdates = true,
    this.guestRsvps = true,
    this.announcements = false,
  });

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
    String? password,
    String? phone,
    String? dateOfBirth,
    String? gender,
    UserRole? role,
    bool? eventReminders,
    bool? invitationUpdates,
    bool? guestRsvps,
    bool? announcements,
  }) {
    return AppUser(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      password: password ?? this.password,
      phone: phone ?? this.phone,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      role: role ?? this.role,
      eventReminders: eventReminders ?? this.eventReminders,
      invitationUpdates: invitationUpdates ?? this.invitationUpdates,
      guestRsvps: guestRsvps ?? this.guestRsvps,
      announcements: announcements ?? this.announcements,
    );
  }
}

class AuthController extends GetxController {
  final Random _random = Random();

  final Rxn<AppUser> registeredHost = Rxn<AppUser>();
  final RxBool isHostLoggedIn = false.obs;

  final RxList<AppUser> guests = <AppUser>[
    const AppUser(
      id: 'guest-1',
      fullName: 'Sara Ahmed',
      email: 'guest@mehfil.com',
      password: 'guest1234',
      phone: '+92 300 1234567',
      dateOfBirth: '15/05/1998',
      gender: 'Female',
      role: UserRole.guest,
    ),
  ].obs;

  final RxnString activeGuestId = RxnString();

  String? _pendingHostName;
  String? _pendingHostEmail;
  String? _pendingHostPassword;
  String? currentOtp;

  AppUser? get currentHost => isHostLoggedIn.value ? registeredHost.value : null;

  AppUser? get currentGuest {
    final id = activeGuestId.value;
    if (id == null) return null;
    return guests.firstWhereOrNull((g) => g.id == id);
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

  String get registeredHostName {
    final host = registeredHost.value;
    if (host != null && host.fullName.trim().isNotEmpty) {
      return host.fullName;
    }
    return 'Mehfil Host';
  }

  String _generateOtp() {
    return (100000 + _random.nextInt(900000)).toString();
  }

  String _generateGuestPassword() {
    return 'mhf${10000 + _random.nextInt(90000)}';
  }

  String _generateGuestEmail(String fullName) {
    final slug = fullName
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '.')
        .replaceAll(RegExp(r'^\.+|\.+$'), '');
    final base = slug.isEmpty ? 'guest' : slug;
    var candidate = '$base@mehfil.guest';
    var suffix = 2;
    while (guests.any((g) => g.email.toLowerCase() == candidate)) {
      candidate = '$base$suffix@mehfil.guest';
      suffix++;
    }
    return candidate;
  }

  /// Creates or returns an existing guest account with sign-in credentials.
  AppUser registerOrGetGuestAccount({
    required String fullName,
    String? email,
  }) {
    final cleanName = fullName.trim().isEmpty ? 'Guest User' : fullName.trim();
    final trimmedEmail = email?.trim().toLowerCase() ?? '';

    if (trimmedEmail.isNotEmpty) {
      final existing = guests.firstWhereOrNull(
        (g) => g.email.toLowerCase() == trimmedEmail,
      );
      if (existing != null) {
        return existing;
      }
    }

    final resolvedEmail =
        trimmedEmail.isNotEmpty ? trimmedEmail : _generateGuestEmail(cleanName);
    final guestUser = AppUser(
      id: 'guest-${DateTime.now().microsecondsSinceEpoch}',
      fullName: cleanName,
      email: resolvedEmail,
      password: _generateGuestPassword(),
      role: UserRole.guest,
    );
    guests.add(guestUser);
    return guestUser;
  }

  String startHostSignup({
    required String fullName,
    required String email,
    required String password,
  }) {
    _pendingHostName = fullName.trim();
    _pendingHostEmail = email.trim();
    _pendingHostPassword = password;
    currentOtp = _generateOtp();
    return currentOtp!;
  }

  String resendOtp() {
    currentOtp = _generateOtp();
    return currentOtp!;
  }

  bool verifyHostOtp(String enteredOtp) {
    if (currentOtp == null || enteredOtp.trim() != currentOtp) {
      return false;
    }
    if (_pendingHostName == null ||
        _pendingHostEmail == null ||
        _pendingHostPassword == null) {
      return false;
    }

    registeredHost.value = AppUser(
      id: 'host-1',
      fullName: _pendingHostName!,
      email: _pendingHostEmail!,
      password: _pendingHostPassword!,
      role: UserRole.host,
    );
    _pendingHostName = null;
    _pendingHostEmail = null;
    _pendingHostPassword = null;
    currentOtp = null;
    return true;
  }

  String? loginHost({required String email, required String password}) {
    final host = registeredHost.value;
    if (host == null) {
      return 'No host account found. Please sign up first.';
    }
    if (host.email.toLowerCase() != email.trim().toLowerCase() ||
        host.password != password) {
      return 'Invalid email or password.';
    }
    isHostLoggedIn.value = true;
    return null;
  }

  String? loginGuest({required String email, required String password}) {
    final normalizedEmail = email.trim().toLowerCase();
    final matched = guests.firstWhereOrNull(
      (g) =>
          g.email.toLowerCase() == normalizedEmail && g.password == password,
    );
    if (matched == null) {
      return 'Invalid guest email or password.';
    }
    activeGuestId.value = matched.id;
    return null;
  }

  void logout(UserRole role) {
    if (role.isHost) {
      isHostLoggedIn.value = false;
    } else {
      activeGuestId.value = null;
    }
  }

  void updateProfile({
    required UserRole role,
    required String fullName,
    required String email,
    required String phone,
    required String dateOfBirth,
    required String gender,
  }) {
    if (role.isHost) {
      final host = registeredHost.value;
      if (host != null) {
        registeredHost.value = host.copyWith(
          fullName: fullName.trim(),
          email: email.trim(),
          phone: phone.trim(),
          dateOfBirth: dateOfBirth.trim(),
          gender: gender,
        );
      }
      return;
    }

    final guestId = activeGuestId.value;
    if (guestId == null) return;
    final index = guests.indexWhere((g) => g.id == guestId);
    if (index != -1) {
      guests[index] = guests[index].copyWith(
        fullName: fullName.trim(),
        email: email.trim(),
        phone: phone.trim(),
        dateOfBirth: dateOfBirth.trim(),
        gender: gender,
      );
      guests.refresh();
    }
  }

  String? changePassword({
    required UserRole role,
    required String currentPassword,
    required String newPassword,
  }) {
    final user = userForRole(role);
    if (user == null) {
      return 'No active account found.';
    }
    if (user.password != currentPassword) {
      return 'Current password is incorrect.';
    }

    if (role.isHost) {
      registeredHost.value = user.copyWith(password: newPassword);
    } else {
      final index = guests.indexWhere((g) => g.id == user.id);
      if (index != -1) {
        guests[index] = guests[index].copyWith(password: newPassword);
        guests.refresh();
      }
    }
    return null;
  }

  void updateNotifications({
    required UserRole role,
    bool? eventReminders,
    bool? invitationUpdates,
    bool? guestRsvps,
    bool? announcements,
  }) {
    final user = userForRole(role);
    if (user == null) return;

    final updated = user.copyWith(
      eventReminders: eventReminders,
      invitationUpdates: invitationUpdates,
      guestRsvps: guestRsvps,
      announcements: announcements,
    );

    if (role.isHost) {
      registeredHost.value = updated;
    } else {
      final index = guests.indexWhere((g) => g.id == user.id);
      if (index != -1) {
        guests[index] = updated;
        guests.refresh();
      }
    }
  }
}
