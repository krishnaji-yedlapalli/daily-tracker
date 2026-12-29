import 'package:daily_tracker_feature/domain/usecases/require_tracker_result.dart';
import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:app_core/core/mixins/helper_methods.dart';
import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';
import 'package:daily_tracker_feature/domain/repository/profiles_cache.dart';
import 'package:daily_tracker_feature/domain/repository/profiles_repository.dart';
import 'package:daily_tracker_feature/domain/repository/session_repository.dart';
import 'package:daily_tracker_feature/shared/params/profile_params.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/analytics/daily_tracker_analytics.dart';

class CreateOrEditProfileUseCase {
  final ProfilesRepository _profilesRepository;
  final ProfilesCache _profilesCache;
  final SessionRepository _sessionRepository;
  final DailyTrackerAnalytics _analytics;

  CreateOrEditProfileUseCase(this._profilesRepository, this._profilesCache,
      this._sessionRepository, this._analytics);

  Future<Either<AppFailure, List<ProfileEntity>>> call(
      ProfileParams params) async {
    try {
      final profiles = await (params.id != null
          ? _editProfile(params)
          : _createProfile(params));
      return Right(profiles);
    } catch (e) {
      return Left(appFailureFrom(e));
    }
  }

  Future<List<ProfileEntity>> _createProfile(ProfileParams params) async {
    final userId = _sessionRepository.accountId;
    if (userId == null) return [];
    var profile = ProfileEntity(null, userId, params.name);
    profile = (await _profilesRepository.createOrEditProfile(profile)).requireValue();
    _profilesCache.addProfile(profile);
    if (profile.id != null) _analytics.logProfileCreated(profile.id!);
    return _profilesCache.profiles;
  }

  Future<List<ProfileEntity>> _editProfile(ProfileParams params) async {
    final userId = _sessionRepository.accountId;
    if (userId == null) return [];
    var profile =
        ProfileEntity(params.id ?? HelperMethods.uuid, userId, params.name);
    profile = (await _profilesRepository.createOrEditProfile(profile)).requireValue();
    _profilesCache.updateProfile(profile);
    return _profilesCache.profiles;
  }
}
