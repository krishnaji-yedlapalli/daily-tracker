import 'dart:convert';

import 'package:sample_latest/features/daily_tracker/domain/entities/profile_entity.dart';
import 'package:sample_latest/features/daily_tracker/domain/entities/user_entity.dart';
import 'package:shared_preferences/src/shared_preferences_async.dart';

class SessionManager {
  SessionManager(this.sharedPreferencesAsync);

  final SharedPreferencesAsync sharedPreferencesAsync;

  String? _userId;
  String? _userEmail;
  String? _token;
  int? _expiresIn;
  ProfileEntity? _profile;

  void initialize(UserAuthEntity userDetails) {
    _userId = userDetails.id;
    _userEmail = userDetails.userEmail;
    _token = userDetails.token;
    _expiresIn = userDetails.expiresIn;

    storeLoginDetails(userDetails);
  }

  /// Loads the session from storage and returns true if login details exist.
  Future<bool> loadSessionFromStorage() async {
    var status = false;
    try {
      status = await sharedPreferencesAsync.containsKey('loginDetails');
      if (status) {
        var loginDetails =
            await sharedPreferencesAsync.getString('loginDetails');
        if (loginDetails != null) {
          initialize(UserAuthEntity.fromJson(jsonDecode(loginDetails)));
          await _loadProfileFromStorage();
        }
      }
    } catch (e) {
      // In a real app, use a proper logger.
      print(e.toString());
    }
    return status;
  }

  Future<bool> _loadProfileFromStorage() async {
    var status = false;
    try {
      status = await sharedPreferencesAsync.containsKey('selected_profile_id');
      if (status) {
        var profileDetails =
            await sharedPreferencesAsync.getString('selected_profile_id');
        if (profileDetails != null) {
          _profile = ProfileEntity.toEntity(jsonDecode(profileDetails));
        }
      }
    } catch (e) {
      // In a real app, use a proper logger.
      print(e.toString());
    }
    return status;
  }

  Future<void> storeProfileDetails(ProfileEntity profile) async {
    try {
      final encodeDetails = jsonEncode(profile.toJson());
      sharedPreferencesAsync.setString('selected_profile_id', encodeDetails);
      _profile = profile;
    } catch (e) {
      print('Error storing profile details');
    }
  }

  Future<void> storeLoginDetails(UserAuthEntity userDetails) async {
    try {
      final encodeDetails = jsonEncode(userDetails.toJson());
      sharedPreferencesAsync.setString('loginDetails', encodeDetails);
    } catch (e) {
      print('Error storing login details');
    }
  }

  String? get accountId {
    return _userId;
  }

  String? get profileId {
    return _profile?.id;
  }

  ProfileEntity? get profile {
    return _profile;
  }

  /// Clears the session, effectively logging the user out.
  Future<void> clear() async {
    // Clear from storage
    await sharedPreferencesAsync.remove('loginDetails');
    await sharedPreferencesAsync.remove('selected_profile_id');

    // Clear from memory
    _userId = null;
    _userEmail = null;
    _token = null;
    _expiresIn = null;
    _profile = null;
  }
}
