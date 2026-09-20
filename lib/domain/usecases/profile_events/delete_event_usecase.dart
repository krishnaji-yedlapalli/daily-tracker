import 'package:daily_tracker_feature/domain/repository/profile_cache.dart';
import 'package:fpdart/fpdart.dart';
import 'package:daily_tracker_feature/data/model/daily_tracker_event_model.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/domain/repository/events_repository.dart';

import 'package:app_core/analytics_exception_handler/exception_handler.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';

class DeleteEventUseCase {
  final ProfileCache _profileCache;

  final EventsRepository _eventsRepository;

  DeleteEventUseCase(this._profileCache, this._eventsRepository);

  Future<Either<List<EventEntity>, ErrorDetails>> call(String eventId) async {
    try {
      await _eventsRepository.deleteEvent(
          _profileCache.profileId, eventId);

      return Left(deleteEventFromList(eventId));
    } catch (e, s) {
      return Right(ExceptionHandler().handleException(e, s));
    }
  }

  List<EventEntity> deleteEventFromList(String eventId) {
    _profileCache.userEvents.removeWhere((e) => eventId == e.id);
    return List.from(_profileCache.userEvents
        .map((e) => DailyTrackerEventModel.fromJson(e.toJson()).toEntity())
        .toList());
  }
}
