import 'package:daily_tracker_feature/domain/usecases/require_tracker_result.dart';
import 'package:daily_tracker_feature/domain/repository/profile_cache.dart';
import 'package:fpdart/fpdart.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/domain/repository/events_repository.dart';

import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import '../../../core/analytics/daily_tracker_analytics.dart';

class DeleteEventUseCase {
  final ProfileCache _profileCache;

  final EventsRepository _eventsRepository;

  final DailyTrackerAnalytics _analytics;

  DeleteEventUseCase(this._profileCache, this._eventsRepository, this._analytics);

  Future<Either<AppFailure, List<EventEntity>>> call(String eventId) async {
    try {
      (await _eventsRepository.deleteEvent(
          _profileCache.profileId, eventId)).requireValue();
      _analytics.logEventDeleted();

      return Right(deleteEventFromList(eventId));
    } catch (e) {
      return Left(appFailureFrom(e));
    }
  }

  List<EventEntity> deleteEventFromList(String eventId) {
    _profileCache.userEvents.removeWhere((e) => eventId == e.id);
    return List<EventEntity>.from(_profileCache.userEvents);
  }
}
