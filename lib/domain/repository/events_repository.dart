import 'package:daily_tracker_feature/domain/usecases/today_events/update_today_event_use_case.dart';
import 'package:daily_tracker_feature/shared/params/create_or_update_event_input.dart';

import '../entities/event_entity.dart';

abstract class EventsRepository {
  Future<List<EventEntity>> fetchEventsBasedOnProfile(String id);

  Future<EventEntity> updateOrCreateEvent(String id, CreateOrUpdateEventInput params);

  Future<EventEntity> updateTodayEvent(UpdateTodayEventParams params);

  Future<bool> deleteEvent(String profileId, String eventId);

  /// Moves [eventId] to [newRank]; server shifts other event ranks.
  Future<bool> updateEventRank(
      String profileId, String eventId, int newRank);
}
