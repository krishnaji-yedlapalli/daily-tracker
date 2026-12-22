import 'package:app_core/core/data/network/app_failure.dart';
import 'package:fpdart/fpdart.dart';
import 'map_tracker_result.dart';
import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';
import 'package:daily_tracker_feature/core/network/daily_tracker_network_constants.dart';
import 'package:daily_tracker_feature/data/model/profile_dto.dart';
import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';
import 'package:daily_tracker_feature/domain/repository/profiles_repository.dart';
import 'package:daily_tracker_feature/domain/repository/session_repository.dart';

class ProfilesRepositoryImpl implements ProfilesRepository {
  ProfilesRepositoryImpl(this._networkClient, this._sessionRepository);

  final NetworkClient _networkClient;
  final SessionRepository _sessionRepository;

  @override
  Future<Either<AppFailure, List<ProfileEntity>>> fetchExistingProfiles() async {
    final result = await _networkClient.makeRequest<List<dynamic>>(
      url: '${DailyTrackerNetworkConstants.profiles}/${_sessionRepository.accountId}',
    );

    return mapTrackerResult(result,
      (response) {
        return (response.data)
            .map<ProfileEntity>(
                (json) => ProfileDto.fromJson(json as Map<String, dynamic>).toProfileEntity())
            .toList();
      },
    );
  }

  @override
  Future<Either<AppFailure, ProfileEntity>> createOrEditProfile(ProfileEntity profile) async {
    final json = profile.toJson();
    json.remove('id');

    final result = await _networkClient.makeRequest<ProfileEntity>(
      url: DailyTrackerNetworkConstants.profile,
      method: RequestType.post,
      body: json,
      decoder: (json) => ProfileDto.fromJson(json).toProfileEntity(),
    );

    return mapTrackerResult(result,
      (response) => response.data,
    );
  }
}
