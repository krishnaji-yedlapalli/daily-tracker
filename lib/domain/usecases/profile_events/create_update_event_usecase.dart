import 'package:daily_tracker_feature/domain/repository/profile_cache.dart';
import 'package:fpdart/fpdart.dart';

import 'package:app_core/analytics_exception_handler/exception_handler.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';
import 'package:app_core/core/mixins/helper_methods.dart';
import '../../../shared/params/create_or_update_event_input.dart';
import '../../../shared/utils/event_sorter_converter.dart';
import '../../entities/event_entity.dart';
import '../../repository/events_repository.dart';

class CreateUpdateEventUseCase {
  CreateUpdateEventUseCase(this._eventsRepository, this._profileCache);

  final EventsRepository _eventsRepository;

  final ProfileCache _profileCache;

  Future<
      Either<
          ErrorDetails,
          ({
            List<EventEntity> userEvents,
            List<EventEntity> todayEvents,
            EventEntity updatedEvent
          })>> call(CreateOrUpdateEventInput input) async {
    try { 
      final eventEntity = await _eventsRepository.updateOrCreateEvent(
          _profileCache.profileId, input);

      final event = _createOrUpdateEvent(eventEntity);

      return Right((
        userEvents: _profileCache.userEvents,
        todayEvents:
            EventSortHelper().getTodaySortedEvent(_profileCache.todayEvents),
        updatedEvent: event
      ));
    } catch (e, s) {
      return Left(ExceptionHandler().handleException(e, s));
    }
  }

  EventEntity _createOrUpdateEvent(EventEntity event) {
    final index = _profileCache.userEvents
        .indexWhere((e) => e.id == event.id);

    if (index == -1) {
      _profileCache.userEvents.add(event);
      _profileCache.todayEvents.add(event);
      _profileCache.userEvents = List.from(_profileCache.userEvents);
    }else{
      _profileCache.userEvents[index] = event;
    }
    return event;
  }
}
