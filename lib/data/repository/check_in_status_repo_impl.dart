import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';
import 'package:daily_tracker_feature/core/network/daily_tracker_network_constants.dart';
import 'package:daily_tracker_feature/domain/entities/check_in_status_entity.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/domain/repository/session_repository.dart';

import '../../domain/repository/check_in_status_repo.dart';
import '../../shared/params/user_check_in_params.dart';
import '../model/daily_tracker_event_model.dart';

class CheckInStatusRepositoryImpl implements CheckInStatusRepository {
  final NetworkClient _networkClient;
  final SessionRepository _sessionRepository;

  CheckInStatusRepositoryImpl(this._networkClient, this._sessionRepository);

  @override
  Future<CheckInStatusEntity> isCheckedIn(UserCheckInParams params) async {
    final result = await _networkClient.makeRequest<Map<String, dynamic>>(
      url: '${DailyTrackerNetworkConstants.dailyCheckIns}/${params.date}/${_sessionRepository.accountId}/${params.profileId}.json',
    );

    return result.fold(
      (failure) => throw Exception(failure.message),
      (response) {
        final data = response.data;
        if (data == null) {
          return CheckInStatusEntity(events: [], status: false);
        }
        final events = (data as Map).entries
            .map<EventEntity>(
                (e) => DailyTrackerEventModel.fromJson(e.value as Map<String, dynamic>).toEntity())
            .toList();
        return CheckInStatusEntity(events: events, status: true);
      },
    );
  }

  @override
  Future<bool> submitUserCheckIn(UserCheckInParams params) async {
    final body = {
      params.profileId: Map.fromEntries(
        params.events.map((e) => MapEntry(e.id!, e.toJson())),
      )
    };

    final result = await _networkClient.makeRequest<dynamic>(
      url: '${DailyTrackerNetworkConstants.dailyCheckIns}/${params.date}/${_sessionRepository.accountId}.json',
      method: RequestType.patch,
      body: body,
    );

    return result.fold(
      (failure) => throw Exception(failure.message),
      (response) => response.data != null,
    );
  }
}
