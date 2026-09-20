import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';
import 'package:daily_tracker_feature/core/network/daily_tracker_network_constants.dart';
import 'package:daily_tracker_feature/data/model/profile_dto.dart';
import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';
import 'package:daily_tracker_feature/domain/repository/profiles_repository.dart';

import '../../core/services/session_manager.dart';

class ProfilesRepositoryImpl implements ProfilesRepository {
  ProfilesRepositoryImpl(this._networkClient, this._sessionManager);

  final NetworkClient _networkClient;
  final SessionManager _sessionManager;

  @override
  Future<List<ProfileEntity>> fetchExistingProfiles() async {
    final result = await _networkClient.makeRequest<List<dynamic>>(
      url: '${DailyTrackerNetworkConstants.profiles}/${_sessionManager.accountId}',
    );

    return result.fold(
      (failure) => throw Exception(failure.message),
      (response) {
        return (response.data)
            .map<ProfileEntity>(
                (json) => ProfileDto.fromJson(json as Map<String, dynamic>).toProfileEntity())
            .toList();
      },
    );
  }

  @override
  Future<ProfileEntity> createOrEditProfile(ProfileEntity profile) async {
    final json = profile.toJson();
    json.remove('id');

    final result = await _networkClient.makeRequest<ProfileEntity>(
      url: DailyTrackerNetworkConstants.profile,
      method: RequestType.post,
      body: json,
      decoder: (json) => ProfileDto.fromJson(json).toProfileEntity(),
    );

    return result.fold(
      (failure) => throw Exception(failure.message),
      (response) => response.data,
    );
  }
}
