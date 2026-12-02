enum UserRole { host, guest }

extension UserRoleX on UserRole {
  bool get isHost => this == UserRole.host;

  String get displayName => isHost ? 'Host User' : 'Guest User';

  String get email => isHost ? 'host@example.com' : 'guest@example.com';

  String get initials => isHost ? 'HU' : 'GU';
}
