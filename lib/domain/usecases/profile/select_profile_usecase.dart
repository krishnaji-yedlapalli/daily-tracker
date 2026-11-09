import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';
import 'package:daily_tracker_feature/domain/repository/profile_cache.dart';
import 'package:daily_tracker_feature/domain/repository/session_repository.dart';

class SelectProfileUseCase {
  SelectProfileUseCase(this._sessionRepository, this._profileCache);

  final SessionRepository _sessionRepository;
  final ProfileCache _profileCache;

  Future<void> call(ProfileEntity profile) async {
    _profileCache.reset();
    await _sessionRepository.storeProfileDetails(profile);
    _profileCache.setSelectedProfile(profile);
  }
}
