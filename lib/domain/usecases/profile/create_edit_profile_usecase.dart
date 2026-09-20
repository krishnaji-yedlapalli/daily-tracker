import 'package:daily_tracker_feature/core/services/session_manager.dart';
import 'package:fpdart/fpdart.dart';
import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';
import 'package:daily_tracker_feature/domain/repository/profiles_repository.dart';
import 'package:daily_tracker_feature/shared/models/profiles_executed_task.dart';
import 'package:daily_tracker_feature/shared/params/profile_params.dart';

import 'package:app_core/analytics_exception_handler/exception_handler.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';
import 'package:app_core/core/mixins/helper_methods.dart';

class CreateOrEditProfileUseCase {
  final ProfilesRepository _profilesRepository;

  final ProfilesExecutedTask _profilesExecutedTask;

  final SessionManager _sessionManager;

  CreateOrEditProfileUseCase(this._profilesRepository,
      this._profilesExecutedTask, this._sessionManager);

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
    final userId = _sessionManager.accountId;
    if (userId == null) return [];
    var profile = ProfileEntity(null, userId, params.name);
    profile = await _profilesRepository.createOrEditProfile(profile);
    _profilesExecutedTask.addProfile = profile;
    return _profilesExecutedTask.profiles;
  }

  Future<List<ProfileEntity>> _editProfile(ProfileParams params) async {
    final userId = _sessionManager.accountId;
    if (userId == null) return [];

    var profile =
        ProfileEntity(params.id ?? HelperMethods.uuid, userId, params.name);
    profile = await _profilesRepository.createOrEditProfile(profile);
    _profilesExecutedTask.updateProfile = profile;
    return _profilesExecutedTask.profiles;
  }
}
