import 'package:app_core/core/data/network/app_failure.dart';
import 'package:fpdart/fpdart.dart';
import 'package:daily_tracker_feature/domain/usecases/today_events/update_today_event_use_case.dart';
import 'package:daily_tracker_feature/shared/params/create_or_update_event_input.dart';

import '../entities/event_entity.dart';

abstract class EventsRepository {
  Future<Either<AppFailure, List<EventEntity>>> fetchEventsBasedOnProfile(String id);

  Future<Either<AppFailure, EventEntity>> updateOrCreateEvent(String id, CreateOrUpdateEventInput params);

  Future<Either<AppFailure, EventEntity>> updateTodayEvent(UpdateTodayEventParams params);

  Future<Either<AppFailure, bool>> deleteEvent(String profileId, String eventId);

  /// Moves [eventId] to [newRank]; server shifts other event ranks.
  Future<Either<AppFailure, bool>> updateEventRank(
      String profileId, String eventId, int newRank);
}
