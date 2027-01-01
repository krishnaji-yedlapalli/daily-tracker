import 'package:app_core/core/firebase/services/firebase_analytics_service.dart';

import '../../domain/repository/profile_cache.dart';
import '../../domain/repository/session_repository.dart';

/// Logs Daily Tracker's analytics events through the app-wide
/// [FirebaseAnalyticsService], stamping every event with the currently
/// selected profile where one is available.
///
/// Never logs personal data (email, name, or anything a user typed) — only
/// internal ids and structural values such as event type or counts.
class DailyTrackerAnalytics {
  DailyTrackerAnalytics(
      this._analytics, this._sessionRepository, this._profileCache);

  final FirebaseAnalyticsService _analytics;
  final SessionRepository _sessionRepository;
  final ProfileCache _profileCache;

  Future<void> logLogin() => _safe(() async {
        await _analytics.setUserId(_sessionRepository.accountId);
        await _analytics.logLogin(loginMethod: 'email');
      });

  Future<void> logSignUp() =>
      _safe(() => _analytics.logSignUp(signUpMethod: 'email'));

  Future<void> logLogout() => _safe(() async {
        await _analytics.setUserProperty(name: 'profile_id', value: null);
        await _analytics.setUserId(null);
        await _analytics.logEvent('dt_logout');
      });

  Future<void> logProfileCreated(String profileId) => _safe(() =>
      _analytics.logEvent('dt_profile_created',
          parameters: {'profile_id': profileId}));

  Future<void> logProfileSelected(String profileId) => _safe(() async {
        await _analytics.setUserProperty(
            name: 'profile_id', value: profileId);
        await _analytics.logEvent('dt_profile_selected',
            parameters: {'profile_id': profileId});
      });

  Future<void> logCheckIn({required int eventCount}) =>
      _logWithProfile('dt_check_in', {'event_count': eventCount});

  Future<void> logEventCreated(String eventType) =>
      _logWithProfile('dt_event_created', {'event_type': eventType});

  Future<void> logEventUpdated(String eventType) =>
      _logWithProfile('dt_event_updated', {'event_type': eventType});

  Future<void> logEventDeleted() =>
      _logWithProfile('dt_event_deleted', const {});

  Future<void> logTaskStarted(String eventType) =>
      _logWithProfile('dt_task_started', {'event_type': eventType});

  Future<void> logTaskCompleted(String eventType) =>
      _logWithProfile('dt_task_completed', {'event_type': eventType});

  Future<void> logTaskSkipped(String eventType) =>
      _logWithProfile('dt_task_skipped', {'event_type': eventType});

  Future<void> _logWithProfile(String name, Map<String, Object> parameters) =>
      _safe(() {
        final profileId = _currentProfileIdOrNull();
        return _analytics.logEvent(name, parameters: {
          if (profileId != null) 'profile_id': profileId,
          ...parameters,
        });
      });

  String? _currentProfileIdOrNull() {
    try {
      return _profileCache.profileId;
    } catch (_) {
      return null;
    }
  }

  Future<void> _safe(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // Analytics must never break a business flow.
    }
  }
}
