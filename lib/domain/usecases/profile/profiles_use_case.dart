import 'package:daily_tracker_feature/domain/usecases/require_tracker_result.dart';
import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:fpdart/fpdart.dart';
import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';
import 'package:daily_tracker_feature/domain/repository/profiles_cache.dart';
import 'package:daily_tracker_feature/domain/repository/profiles_repository.dart';

class ProfilesUseCase {
  ProfilesUseCase(this._repository, this._profilesCache);

  final ProfilesRepository _repository;
  final ProfilesCache _profilesCache;

  Future<Either<AppFailure, List<ProfileEntity>>> call() async {
    try {
      final profiles = (await _repository.fetchExistingProfiles()).requireValue();
      _profilesCache.setProfiles(profiles);
      return Right(profiles);
    } catch (error) {
      return Left(appFailureFrom(error));
    }
  }
}
