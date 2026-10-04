import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';
import 'package:daily_tracker_feature/domain/entities/user_entity.dart';

abstract class SessionRepository {
  /// Loads session from persistent storage.
  /// Returns true if a valid session was found.
  Future<bool> loadSession();

  /// Persists user login details and initialises the in-memory session.
  Future<void> storeLoginDetails(UserAuthEntity user);

  /// Persists the selected profile and caches it in memory.
  Future<void> storeProfileDetails(ProfileEntity profile);

  /// Clears the session from both storage and memory (logout).
  Future<void> clearSession();

  /// The authenticated user's account ID. Null if not logged in.
  String? get accountId;

  /// JWT access token from the last login. Null if not logged in.
  String? get token;

  /// The selected profile's ID. Null if no profile selected.
  String? get profileId;

  /// The selected profile. Null if no profile selected.
  ProfileEntity? get profile;
}
