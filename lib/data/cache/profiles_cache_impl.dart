import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';
import 'package:daily_tracker_feature/domain/repository/profiles_cache.dart';

class ProfilesCacheImpl implements ProfilesCache {
  List<ProfileEntity> _profiles = [];

  @override
  void setProfiles(List<ProfileEntity> profiles) {
    _profiles = profiles;
  }

  @override
  void addProfile(ProfileEntity profile) {
    _profiles.add(profile);
  }

  @override
  void updateProfile(ProfileEntity profile) {
    final index = _profiles.indexWhere((p) => p.id == profile.id);
    if (index != -1) _profiles[index] = profile;
  }

  @override
  void deleteProfile(String id) {
    _profiles.removeWhere((p) => p.id == id);
  }

  @override
  List<ProfileEntity> get profiles => _profiles;

  @override
  ProfileEntity getProfileById(String id) =>
      _profiles.firstWhere((p) => p.id == id);
}
