import 'dart:convert';

import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';
import 'package:daily_tracker_feature/domain/entities/user_entity.dart';
import 'package:daily_tracker_feature/domain/repository/session_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionRepositoryImpl implements SessionRepository {
  SessionRepositoryImpl(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const _loginDetailsKey = 'loginDetails';
  static const _profileKey = 'selected_profile_id';

  String? _accountId;
  String? _token;
  ProfileEntity? _profile;

  @override
  Future<bool> loadSession() async {
    try {
      final hasLogin = await _prefs.containsKey(_loginDetailsKey);
      if (!hasLogin) return false;

      final loginJson = await _prefs.getString(_loginDetailsKey);
      if (loginJson == null) return false;

      final user = UserAuthEntity.fromJson(jsonDecode(loginJson));
      _accountId = user.id;
      _token = user.token;
      await _storeLoginDetails(user);
      await _loadProfileFromStorage();
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> storeLoginDetails(UserAuthEntity user) async {
    _accountId = user.id;
    _token = user.token;
    await _storeLoginDetails(user);
  }

  @override
  Future<void> storeProfileDetails(ProfileEntity profile) async {
    try {
      await _prefs.setString(_profileKey, jsonEncode(profile.toJson()));
      _profile = profile;
    } catch (_) {}
  }

  @override
  Future<void> clearSession() async {
    await _prefs.remove(_loginDetailsKey);
    await _prefs.remove(_profileKey);
    _accountId = null;
    _token = null;
    _profile = null;
  }

  @override
  String? get accountId => _accountId;

  @override
  String? get token => _token;

  @override
  String? get profileId => _profile?.id;

  @override
  ProfileEntity? get profile => _profile;

  // ---------------------------------------------------------------------------
  // Private helpers

  Future<void> _storeLoginDetails(UserAuthEntity user) async {
    try {
      await _prefs.setString(_loginDetailsKey, jsonEncode(user.toJson()));
    } catch (_) {}
  }

  Future<void> _loadProfileFromStorage() async {
    try {
      final hasProfile = await _prefs.containsKey(_profileKey);
      if (!hasProfile) return;
      final profileJson = await _prefs.getString(_profileKey);
      if (profileJson != null) {
        _profile = ProfileEntity.toEntity(jsonDecode(profileJson));
      }
    } catch (_) {}
  }
}
