import 'package:app_core/core/data/network/app_failure.dart';
import 'package:fpdart/fpdart.dart';
import 'map_tracker_result.dart';
import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';
import 'package:daily_tracker_feature/core/network/daily_tracker_network_constants.dart';
import 'package:daily_tracker_feature/domain/entities/check_in_status_entity.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/domain/repository/session_repository.dart';

import '../../domain/repository/check_in_status_repo.dart';
import '../../shared/params/user_check_in_params.dart';
import '../model/daily_tracker_event_converter.dart';
import '../model/daily_tracker_event_model.dart';

class CheckInStatusRepositoryImpl implements CheckInStatusRepository {
  final NetworkClient _networkClient;
  final SessionRepository _sessionRepository;

  CheckInStatusRepositoryImpl(this._networkClient, this._sessionRepository);

  @override
  Future<Either<AppFailure, CheckInStatusEntity>> isCheckedIn(UserCheckInParams params) async {
    final result = await _networkClient.makeRequest<Map>(
      url: '${DailyTrackerNetworkConstants.dailyCheckIns}/${_sessionRepository.accountId}/${params.profileId}',
    );

    return mapTrackerResult(result,
      (response) {
        final data = response.data;
        if (!data['hasCheckedIn']) {
          return CheckInStatusEntity(events: [], status: false);
        }
        final events = data['profileEvents']
            .map<EventEntity>((e) => DailyTrackerEventConverter.toEntity(
                DailyTrackerEventModel.fromJson(e as Map<String, dynamic>)))
            .toList();
        return CheckInStatusEntity(events: events, status: true);
      },
    );
  }

  @override
  Future<Either<AppFailure, List<EventEntity>>> submitUserCheckIn(UserCheckInParams params) async {
    
    final result = await _networkClient.makeRequest<dynamic>(
      url: '${DailyTrackerNetworkConstants.dailyCheckIns}/${_sessionRepository.accountId}/${_sessionRepository.profileId}',
      method: RequestType.post,
    );

    return mapTrackerResult(result,
      (response) => response.data
          .map<EventEntity>((e) => DailyTrackerEventConverter.toEntity(
              DailyTrackerEventModel.fromJson(e as Map<String, dynamic>)))
          .toList(),
    );
  }
}
