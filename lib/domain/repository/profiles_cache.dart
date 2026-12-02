import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';

abstract class ProfilesCache {
  /// Replaces the entire profiles list.
  void setProfiles(List<ProfileEntity> profiles);

  /// Adds a new profile to the list.
  void addProfile(ProfileEntity profile);

  /// Updates an existing profile in the list by ID.
  void updateProfile(ProfileEntity profile);

  /// Removes a profile from the list by ID.
  void deleteProfile(String id);

  /// Returns all cached profiles.
  List<ProfileEntity> get profiles;

  /// Returns a profile by ID. Throws if not found.
  ProfileEntity getProfileById(String id);
}
