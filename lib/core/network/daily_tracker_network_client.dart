import 'package:app_core/core/data/interceptors/auth_interceptor.dart';
import 'package:app_core/core/data/interceptors/token_refresh_interceptor.dart';
import 'package:app_core/core/data/network/network_client.dart';
import 'package:daily_tracker_feature/core/network/daily_tracker_auth_interceptor.dart';
import 'package:daily_tracker_feature/core/network/daily_tracker_network_constants.dart';
import 'package:daily_tracker_feature/domain/repository/session_repository.dart';
import 'package:http_certificate_pinning/http_certificate_pinning.dart';

/// Builds the daily-tracker journey [NetworkClient] from a core parent client.
class DailyTrackerNetworkClient {
  DailyTrackerNetworkClient._();

  /// Clones [parent] with the daily-tracker base URL and session-based auth.
  ///
  /// Excludes host cert-pinning and token-refresh (localhost / no DT refresh).
  /// Replaces core [AuthInterceptor] with [DailyTrackerAuthInterceptor].
  static NetworkClient create({
    required NetworkClient parent,
    required SessionRepository sessionRepository,
  }) {
    return parent.createJourneyClient(
      baseUrl: DailyTrackerNetworkConstants.baseUrl,
      overrideInterceptors: {
        AuthInterceptor: DailyTrackerAuthInterceptor(sessionRepository),
      },
      excludeInterceptorTypes: {
        TokenRefreshInterceptor,
        CertificatePinningInterceptor,
      },
    );
  }
}
