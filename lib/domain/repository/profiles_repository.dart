import 'package:app_core/core/data/network/app_failure.dart';
import 'package:fpdart/fpdart.dart';
import '../entities/profile_entity.dart';

abstract class ProfilesRepository {
  Future<Either<AppFailure, List<ProfileEntity>>> fetchExistingProfiles();

  Future<Either<AppFailure, ProfileEntity>> createOrEditProfile(ProfileEntity profile);
}
