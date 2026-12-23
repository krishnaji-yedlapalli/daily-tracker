import 'dart:convert';

import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';
import 'package:daily_tracker_feature/domain/entities/user_entity.dart';
import 'package:daily_tracker_feature/domain/repository/session_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SessionRepositoryImpl implements SessionRepository {
  SessionRepositoryImpl(this._prefs, {FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  final SharedPreferencesAsync _prefs;
  final FlutterSecureStorage _secureStorage;
  static const _tokenKey = 'daily_tracker.access_token';

  static const _loginDetailsKey = 'daily_tracker.loginDetails';
  static const _legacyLoginDetailsKey = 'loginDetails';
  static const _profileKey = 'daily_tracker.selected_profile_id';
  static const _legacyProfileKey = 'selected_profile_id';

  String? _accountId;
  String? _token;
  ProfileEntity? _profile;

  @override
  Future<bool> loadSession() async {
    try {
      await _migrateLegacyKeys();
      final hasLogin = await _prefs.containsKey(_loginDetailsKey);
      if (!hasLogin) return false;

      final loginJson = await _prefs.getString(_loginDetailsKey);
      if (loginJson == null) return false;

      final loginData = Map<String, dynamic>.from(jsonDecode(loginJson) as Map);
      var token = await _secureStorage.read(key: _tokenKey);
      token ??= loginData['token'] as String?;
      if (token == null || !_isTokenValid(token)) return false;
      await _secureStorage.write(key: _tokenKey, value: token);
      loginData['token'] = token;
      final user = UserAuthEntity.fromJson(loginData);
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
    await _secureStorage.write(key: _tokenKey, value: user.token);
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
    await _secureStorage.delete(key: _tokenKey);
    await _prefs.remove(_loginDetailsKey);
    await _prefs.remove(_profileKey);
    await _prefs.remove(_legacyLoginDetailsKey);
    await _prefs.remove(_legacyProfileKey);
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

  bool _isTokenValid(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return false;
      final payload = jsonDecode(utf8.decode(base64Url.decode(
        base64Url.normalize(parts[1])))) as Map<String, dynamic>;
      final exp = payload['exp'];
      return exp is int &&
          DateTime.fromMillisecondsSinceEpoch(exp * 1000).isAfter(DateTime.now());
    } catch (_) {
      return false;
    }
  }

  Future<void> _migrateLegacyKeys() async {
    if (!await _prefs.containsKey(_loginDetailsKey)) {
      final legacy = await _prefs.getString(_legacyLoginDetailsKey);
      if (legacy != null) await _prefs.setString(_loginDetailsKey, legacy);
    }
    if (!await _prefs.containsKey(_profileKey)) {
      final legacy = await _prefs.getString(_legacyProfileKey);
      if (legacy != null) await _prefs.setString(_profileKey, legacy);
    }
    await _prefs.remove(_legacyLoginDetailsKey);
    await _prefs.remove(_legacyProfileKey);
  }

  // ---------------------------------------------------------------------------
  // Private helpers

  Future<void> _storeLoginDetails(UserAuthEntity user) async {
    try {
      final metadata = user.toJson()..remove('token');
      await _prefs.setString(_loginDetailsKey, jsonEncode(metadata));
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
