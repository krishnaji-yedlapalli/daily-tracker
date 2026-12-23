abstract class DailyTrackerNetworkConstants {
  /// Named GetIt registration for the daily tracker [NetworkClient].
  static const String clientName = 'daily_tracker';

  /// SharedPreferences key for persisting the overridden base URL.
  static const String baseUrlPrefKey = 'daily_tracker_base_url';

  /// Default base URL for the daily tracker API.
  static const String defaultBaseUrl = 'https://dailytracker-bqgudsdkbzb5emgs.westus3-01.azurewebsites.net/api/';

  /// Base URL for the daily tracker API.
  /// Can be overridden at runtime (e.g. from the login page dev tool).
  static String baseUrl = 'https://dailytracker-bqgudsdkbzb5emgs.westus3-01.azurewebsites.net/api/';
  // static String baseUrl = 'https://dailytracker-bqgudsdkbzb5emgs.westus3-01.azurewebsites.net/api/';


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
