import 'package:app_core/core/data/network/app_failure.dart';
import 'package:fpdart/fpdart.dart';
import 'map_tracker_result.dart';
import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';
import 'package:daily_tracker_feature/core/network/daily_tracker_network_constants.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/domain/repository/session_repository.dart';
import 'package:daily_tracker_feature/domain/usecases/today_events/update_today_event_use_case.dart';
import 'package:daily_tracker_feature/shared/params/create_or_update_event_input.dart';

import '../../domain/repository/events_repository.dart';
import '../model/daily_tracker_event_converter.dart';
import '../model/daily_tracker_event_model.dart';

class EventRepositoryImpl implements EventsRepository {
  final NetworkClient _networkClient;
  final SessionRepository _sessionRepository;

  EventRepositoryImpl(this._networkClient, this._sessionRepository);

  @override
  Future<Either<AppFailure, List<EventEntity>>> fetchEventsBasedOnProfile(String profileId) async {
    final result = await _networkClient.makeRequest<List>(
      url: '${DailyTrackerNetworkConstants.events}/$profileId',
    );

    return mapTrackerResult(result,
      (response) {
        final data = response.data;
        return data
            .map<EventEntity>((e) => DailyTrackerEventConverter.toEntity(
                DailyTrackerEventModel.fromJson(e as Map<String, dynamic>)))
            .toList();
      },
    );
  }

  @override
  Future<Either<AppFailure, EventEntity>> updateOrCreateEvent(
     String profileId, CreateOrUpdateEventInput params) async {
    final event = <String, dynamic>{
      'userId': _sessionRepository.accountId,
      'profileId': profileId,
      'eventType': params.eventType,
      'title': params.title,
      'description': params.description,
      'selectedDateTime': params.selectedDateTime,
      'actionList':
          params.actionCheckList.map((action) => action.toJson()).toList(),
    };
    if (params.eventId != null) {
      event['id'] = params.eventId;
    }
    if (params.cutOffTime != null) {
      event['cutOffTime'] = params.cutOffTime;
    }
    if (params.warningMessage?.isNotEmpty ?? false) {
      event['warningMessage'] = params.warningMessage;
    }

    final result = await _networkClient.makeRequest<dynamic>(
      url: DailyTrackerNetworkConstants.events,
      method: RequestType.post,
      body: event,
    );

    return mapTrackerResult(result,
      (response) => DailyTrackerEventConverter.toEntity(
          DailyTrackerEventModel.fromJson(response.data as Map<String, dynamic>)),
    );
  }

  @override
  Future<Either<AppFailure, EventEntity>> updateTodayEvent(UpdateTodayEventParams params) async {
    
    final requesObj = {
      'id' : params.id,
      'status' : params.status,
      'startDateTime' : params.startDateTime,
      'endDateTime' : params.endDateTime,
    };
    
    final result = await _networkClient.makeRequest<dynamic>(
      url: DailyTrackerNetworkConstants.profileEvents,
      method: RequestType.patch,
      body: requesObj,
    );

    return mapTrackerResult(result,
      (response) => DailyTrackerEventConverter.toEntity(
          DailyTrackerEventModel.fromJson(response.data as Map<String, dynamic>)),
    );
  }

  @override
  Future<Either<AppFailure, bool>> deleteEvent(String profileId, String eventId) async {
    final result = await _networkClient.makeRequest<dynamic>(
      url:
          '${DailyTrackerNetworkConstants.events}/${_sessionRepository.accountId}/$profileId/$eventId',
      method: RequestType.delete,
    );

    return mapTrackerResult(result,
      (response) => response.data != null,
    );
  }

  @override
  Future<Either<AppFailure, bool>> updateEventRank(
      String profileId, String eventId, int rank) async {
    // final body = {for (var event in events) event.id: event.toJson()};

    final result = await _networkClient.makeRequest<Map<String, dynamic>>(
      url:
          '${DailyTrackerNetworkConstants.events}/$profileId/$eventId',
      method: RequestType.patch,
      queryParameters: {
        'newRank' : rank
      }
    );

    return mapTrackerResult(result, (_) => true);
  }
}
