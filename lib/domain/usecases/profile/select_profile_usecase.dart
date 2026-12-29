import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';
import 'package:daily_tracker_feature/domain/repository/profile_cache.dart';
import 'package:daily_tracker_feature/domain/repository/session_repository.dart';

import '../../../core/analytics/daily_tracker_analytics.dart';

class SelectProfileUseCase {
  SelectProfileUseCase(
      this._sessionRepository, this._profileCache, this._analytics);

  final SessionRepository _sessionRepository;
  final ProfileCache _profileCache;
  final DailyTrackerAnalytics _analytics;

  Future<void> call(ProfileEntity profile) async {
    _profileCache.reset();
    await _sessionRepository.storeProfileDetails(profile);
    _profileCache.setSelectedProfile(profile);
    if (profile.id != null) _analytics.logProfileSelected(profile.id!);
  }
}
