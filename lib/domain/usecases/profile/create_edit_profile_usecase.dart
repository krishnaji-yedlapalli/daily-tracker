import 'package:app_core/analytics_exception_handler/exception_handler.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';
import 'package:app_core/core/mixins/helper_methods.dart';
import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';
import 'package:daily_tracker_feature/domain/repository/profiles_cache.dart';
import 'package:daily_tracker_feature/domain/repository/profiles_repository.dart';
import 'package:daily_tracker_feature/domain/repository/session_repository.dart';
import 'package:daily_tracker_feature/shared/params/profile_params.dart';
import 'package:fpdart/fpdart.dart';

class CreateOrEditProfileUseCase {
  final ProfilesRepository _profilesRepository;
  final ProfilesCache _profilesCache;
  final SessionRepository _sessionRepository;

  CreateOrEditProfileUseCase(
      this._profilesRepository, this._profilesCache, this._sessionRepository);

  Future<Either<List<ProfileEntity>, ErrorDetails>> call(
      ProfileParams params) async {
    try {
      final profiles = await (params.id != null
          ? _editProfile(params)
          : _createProfile(params));
      return Left(profiles);
    } catch (e, s) {
      return Right(ExceptionHandler().handleException(e, s));
    }
  }

  Future<List<ProfileEntity>> _createProfile(ProfileParams params) async {
    final userId = _sessionRepository.accountId;
    if (userId == null) return [];
    var profile = ProfileEntity(null, userId, params.name);
    profile = await _profilesRepository.createOrEditProfile(profile);
    _profilesCache.addProfile(profile);
    return _profilesCache.profiles;
  }

  Future<List<ProfileEntity>> _editProfile(ProfileParams params) async {
    final userId = _sessionRepository.accountId;
    if (userId == null) return [];
    var profile =
        ProfileEntity(params.id ?? HelperMethods.uuid, userId, params.name);
    profile = await _profilesRepository.createOrEditProfile(profile);
    _profilesCache.updateProfile(profile);
    return _profilesCache.profiles;
  }
}
