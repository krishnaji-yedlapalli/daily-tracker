import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/network/network_client_config.dart';
import 'package:app_core/core/data/network/network_client_factory.dart';
import 'package:app_core/core/data/network/pinning_policy.dart';
import 'package:app_core/core/data/strategy/passthrough_url_strategy.dart';
import 'package:app_core/core/environment/env_config.dart';
import 'package:daily_tracker_feature/core/network/daily_tracker_auth_interceptor.dart';
import 'package:daily_tracker_feature/domain/repository/session_repository.dart';

class DailyTrackerNetworkModule {
  static NetworkClient build({required SessionRepository sessionRepository, required void Function() onSessionExpired}) {
    const baseUrl = "https://dailytracker-bqgudsdkbzb5emgs.westus3-01.azurewebsites.net/api/" ?? EnvConfig.dailyTrackerBaseUrl;
    return NetworkClientFactory.create(NetworkClientConfig(
      baseUrl: baseUrl,
      urlStrategy: PassthroughUrlStrategy(),
      pinningPolicy: baseUrl.startsWith('https://') &&
              EnvConfig.dailyTrackerPins.isNotEmpty
          ? PinningPolicy.certificateFingerprints(EnvConfig.dailyTrackerPins)
          : const PinningPolicy.none(),
      interceptors: [DailyTrackerAuthInterceptor(sessionRepository, onSessionExpired: onSessionExpired)],
    ));
  }
}
