import 'package:sample_latest/core/data/utils/service_enums_typedef.dart';
import 'package:daily_tracker_feature/data/model/profile_dto.dart';
import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';
import 'package:daily_tracker_feature/domain/repository/profiles_repository.dart';

import 'package:sample_latest/core/data/base_service.dart';
import 'package:sample_latest/core/data/urls.dart';
import '../../core/services/session_manager.dart';

class ProfilesRepositoryImpl implements ProfilesRepository {
  ProfilesRepositoryImpl(this.baseService, this._sessionManager);

  final BaseService baseService;
  final SessionManager _sessionManager;

  @override
  Future<List<ProfileEntity>> fetchExistingProfiles() async {
    var users = <ProfileEntity>[];

    final response = await baseService.makeRequest(
        url: '${Urls.profiles}/${_sessionManager.accountId}/profiles.json');
    if (response != null && response is Map && response.keys.isNotEmpty) {
      users = response.entries
          .map<ProfileEntity>(
              (json) => ProfileDto.fromJson(json.value).toProfileEntity())
          .toList();
    }
    return users;
  }

  @override
  Future<ProfileEntity> createOrEditProfile(ProfileEntity profile) async {
    final response = await baseService.makeRequest(
        url:
            '${Urls.profiles}/${_sessionManager.accountId}/profiles/${profile.id}.json',
        body: profile.toJson(),
        method: RequestType.patch);
    if (response != null) {
      profile = ProfileDto.fromJson(response).toProfileEntity();
    } else {
      throw Exception('No profile was created');
    }
    return profile;
  }
}
