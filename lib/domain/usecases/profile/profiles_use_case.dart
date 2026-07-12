import 'package:daily_tracker_feature/domain/repository/profiles_repository.dart';
import 'package:daily_tracker_feature/shared/models/profiles_executed_task.dart';

import '../../entities/profile_entity.dart';

class ProfilesUseCase {
  ProfilesUseCase(this._repository, this._profilesExecutedTask);

  final ProfilesRepository _repository;

  final ProfilesExecutedTask _profilesExecutedTask;

  Future<List<ProfileEntity>> call() async {
    final profiles = await _repository.fetchExistingProfiles();
    _profilesExecutedTask.setProfiles = profiles;
    return profiles;
  }
}
