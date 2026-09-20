import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';
import 'package:daily_tracker_feature/domain/repository/profiles_cache.dart';
import 'package:daily_tracker_feature/domain/repository/profiles_repository.dart';

class ProfilesUseCase {
  ProfilesUseCase(this._repository, this._profilesCache);

  final ProfilesRepository _repository;
  final ProfilesCache _profilesCache;

  Future<List<ProfileEntity>> call() async {
    final profiles = await _repository.fetchExistingProfiles();
    _profilesCache.setProfiles(profiles);
    return profiles;
  }
}
