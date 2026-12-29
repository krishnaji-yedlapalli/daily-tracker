import 'package:daily_tracker_feature/domain/usecases/require_tracker_result.dart';
import 'package:daily_tracker_feature/domain/repository/profile_cache.dart';
import 'package:fpdart/fpdart.dart';

import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import '../../../core/analytics/daily_tracker_analytics.dart';
import '../../../shared/params/create_or_update_event_input.dart';
import '../../../shared/utils/event_sorter_converter.dart';
import '../../entities/event_entity.dart';
import '../../repository/events_repository.dart';

class CreateUpdateEventUseCase {
  CreateUpdateEventUseCase(
      this._eventsRepository, this._profileCache, this._analytics);

  final EventsRepository _eventsRepository;

  final ProfileCache _profileCache;

  final DailyTrackerAnalytics _analytics;

  Future<
      Either<
          AppFailure,
          ({
            List<EventEntity> userEvents,
            List<EventEntity> todayEvents,
            EventEntity updatedEvent
          })>> call(CreateOrUpdateEventInput input) async {
    try {
      final eventEntity = (await _eventsRepository.updateOrCreateEvent(
          _profileCache.profileId, input)).requireValue();

      final event = _createOrUpdateEvent(eventEntity);

      return Right((
        userEvents: _profileCache.userEvents,
        todayEvents:
            EventSortHelper().getTodaySortedEvent(_profileCache.todayEvents),
        updatedEvent: event
      ));
    } catch (e) {
      return Left(appFailureFrom(e));
    }
  }

  EventEntity _createOrUpdateEvent(EventEntity event) {
    final index = _profileCache.userEvents
        .indexWhere((e) => e.id == event.id);

    if (index == -1) {
      _profileCache.userEvents.add(event);
      _profileCache.todayEvents.add(event);
      _profileCache.userEvents = List.from(_profileCache.userEvents);
      _analytics.logEventCreated(event.eventType);
    }else{
      _profileCache.userEvents[index] = event;
      _analytics.logEventUpdated(event.eventType);
    }
    return event;
  }
}
