import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/network/network_injection_module.dart';
import 'package:get_it/get_it.dart';

/// Cancels all in-flight requests on the Daily Tracker scoped [NetworkClient].
///
/// Call this after session termination (401 response or explicit logout) so
/// requests started under the previous session don't resolve after the
/// session has already been cleared and the user has navigated away.
abstract class DailyTrackerNetworkCancellation {
  static void cancelAllRequests() {
    GetIt.instance<NetworkClient>(instanceName: NetworkClientName.dailyTracker)
        .cancelAllRequests();
  }
}
