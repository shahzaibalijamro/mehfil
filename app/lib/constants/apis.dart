class APIENDPOINTS {
  APIENDPOINTS._();

  static const String _baseUrl = 'https://mehfil-eta.vercel.app/api';

  // Health
  static const String health = '$_baseUrl/health';

  // Auth
  static const String signup = '$_baseUrl/auth/signup';
  static const String resendOtp = '$_baseUrl/auth/resend-otp';
  static const String verifyOtp = '$_baseUrl/auth/verify-otp';
  static const String login = '$_baseUrl/auth/login';
  static const String refresh = '$_baseUrl/auth/refresh';
  static const String logout = '$_baseUrl/auth/logout';
  static const String forgotPassword = '$_baseUrl/auth/forgot-password';
  static const String resetPassword = '$_baseUrl/auth/reset-password';

  // Current User & Settings
  static const String usersMe = '$_baseUrl/users/me';
  static const String usersMeAvatar = '$_baseUrl/users/me/avatar';
  static const String usersMePassword = '$_baseUrl/users/me/password';
  static const String usersMeNotifications = '$_baseUrl/users/me/notifications';

  // Host Events
  static const String events = '$_baseUrl/events';
  static String eventById(String eventId) => '$_baseUrl/events/$eventId';

  // Event Activities
  static String eventActivities(String eventId) =>
      '$_baseUrl/events/$eventId/activities';
  static String eventActivityById(String eventId, String activityId) =>
      '$_baseUrl/events/$eventId/activities/$activityId';

  // Event Invitation Design
  static String eventInvitation(String eventId) =>
      '$_baseUrl/events/$eventId/invitation';

  // Event Photos
  static String eventPhotos(String eventId) =>
      '$_baseUrl/events/$eventId/photos';
  static String eventPhotoById(String eventId, String photoId) =>
      '$_baseUrl/events/$eventId/photos/$photoId';

  // Host Guest Book
  static String eventGuests(String eventId) =>
      '$_baseUrl/events/$eventId/guests';
  static String eventGuestById(String eventId, String guestId) =>
      '$_baseUrl/events/$eventId/guests/$guestId';
  static String eventGuestResetCredentials(String eventId, String guestId) =>
      '$_baseUrl/events/$eventId/guests/$guestId/reset-credentials';

  // Host Seating Tables
  static String eventTables(String eventId) =>
      '$_baseUrl/events/$eventId/tables';
  static String eventTablesBatch(String eventId) =>
      '$_baseUrl/events/$eventId/tables/batch';
  static String eventTableById(String eventId, String tableId) =>
      '$_baseUrl/events/$eventId/tables/$tableId';
  static String eventTableAssign(String eventId, String tableId) =>
      '$_baseUrl/events/$eventId/tables/$tableId/assign';
  static String eventTableUnassign(
    String eventId,
    String tableId,
    String guestId,
  ) => '$_baseUrl/events/$eventId/tables/$tableId/assign/$guestId';

  // Guest Portal
  static const String guestInvitations = '$_baseUrl/guest/invitations';
  static String guestInvitationById(String eventId) =>
      '$_baseUrl/guest/invitations/$eventId';
  static String guestInvitationRsvp(String eventId) =>
      '$_baseUrl/guest/invitations/$eventId/rsvp';

  // Uploads & Cloudinary
  static const String uploadSignature = '$_baseUrl/uploads/signature';
  static String cloudinaryImageUpload(String cloudName) =>
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload';
}
