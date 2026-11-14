import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';
import 'package:daily_tracker_feature/core/network/daily_tracker_network_constants.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/domain/repository/session_repository.dart';
import 'package:daily_tracker_feature/domain/usecases/today_events/update_today_event_use_case.dart';
import 'package:daily_tracker_feature/shared/params/create_or_update_event_input.dart';

import '../../domain/repository/events_repository.dart';
import '../../shared/params/today_event_update_param.dart';
import '../model/daily_tracker_event_model.dart';

class EventRepositoryImpl implements EventsRepository {
  final NetworkClient _networkClient;
  final SessionRepository _sessionRepository;

  EventRepositoryImpl(this._networkClient, this._sessionRepository);

  @override
  Future<List<EventEntity>> fetchEventsBasedOnProfile(String profileId) async {
    final result = await _networkClient.makeRequest<List>(
      url: '${DailyTrackerNetworkConstants.events}/$profileId',
    );

    return result.fold(
      (failure) => throw Exception(failure.message),
      (response) {
        final data = response.data;
        return data
            .map<EventEntity>((e) =>
                DailyTrackerEventModel.fromJson(e as Map<String, dynamic>)
                    .toEntity())
            .toList();
      },
    );
  }

  @override
  Future<EventEntity> updateOrCreateEvent(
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

    return result.fold(
      (failure) => throw Exception(failure.message),
      (response) => EventEntity.fromJson(response.data),
    );
  }

  @override
  Future<EventEntity> updateTodayEvent(UpdateTodayEventParams params) async {
    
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

    return result.fold(
      (failure) => throw Exception(failure.message),
      (response) => EventEntity.fromJson(response.data),
    );
  }

  @override
  Future<bool> deleteEvent(String profileId, String eventId) async {
    final result = await _networkClient.makeRequest<dynamic>(
      url:
          '${DailyTrackerNetworkConstants.events}/${_sessionRepository.accountId}/$profileId/$eventId',
      method: RequestType.delete,
    );

    return result.fold(
      (failure) => throw Exception(failure.message),
      (response) => response.data != null,
    );
  }

  @override
  Future<List<EventEntity>> updateEventList(
      String profileId, List<EventEntity> events) async {
    final body = {for (var event in events) event.id: event.toJson()};

    final result = await _networkClient.makeRequest<Map<String, dynamic>>(
      url:
          '${DailyTrackerNetworkConstants.events}/${_sessionRepository.accountId}/$profileId.json',
      method: RequestType.patch,
      body: body,
    );

    return result.fold(
      (failure) => throw Exception(failure.message),
      (response) {
        final data = response.data;
        if (data.isEmpty) return events;
        return data.entries
            .map<EventEntity>((e) =>
                DailyTrackerEventModel.fromJson(e.value as Map<String, dynamic>)
                    .toEntity())
            .toList();
      },
    );
  }
}
