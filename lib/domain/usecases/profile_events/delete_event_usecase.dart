import 'package:daily_tracker_feature/domain/usecases/require_tracker_result.dart';
import 'package:daily_tracker_feature/domain/repository/profile_cache.dart';
import 'package:fpdart/fpdart.dart';
import 'package:daily_tracker_feature/data/model/daily_tracker_event_model.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/domain/repository/events_repository.dart';

import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';

class DeleteEventUseCase {
  final ProfileCache _profileCache;

  final EventsRepository _eventsRepository;

  DeleteEventUseCase(this._profileCache, this._eventsRepository);

  Future<Either<AppFailure, List<EventEntity>>> call(String eventId) async {
    try {
      (await _eventsRepository.deleteEvent(
          _profileCache.profileId, eventId)).requireValue();

      return Right(deleteEventFromList(eventId));
    } catch (e) {
      return Left(appFailureFrom(e));
    }
  }

  List<EventEntity> deleteEventFromList(String eventId) {
    _profileCache.userEvents.removeWhere((e) => eventId == e.id);
    return List.from(_profileCache.userEvents
        .map((e) => DailyTrackerEventModel.fromJson(e.toJson()).toEntity())
        .toList());
  }
}
