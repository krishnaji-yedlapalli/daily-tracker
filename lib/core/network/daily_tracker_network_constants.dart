abstract class DailyTrackerNetworkConstants {
  /// Named GetIt registration for the daily tracker [NetworkClient].
  static const String clientName = 'daily_tracker';

  /// Base URL for the daily tracker API.
  /// Override this per environment as needed.
  static const String baseUrl = 'http://localhost:5168/api/';

  // Endpoints
  static const String auth = 'auth';
  static const String login = 'auth/login';
  static const String register = 'auth/register';
  static const String profiles = 'profiles';
  static const String profile = 'profile';
  static const String events = 'events';
  static const String profileEvents = 'profile-events';
  static const String dailyCheckIns = 'CheckIn';
}
