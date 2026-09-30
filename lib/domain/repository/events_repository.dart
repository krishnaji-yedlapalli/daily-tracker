import 'package:daily_tracker_feature/shared/params/create_or_update_event_input.dart';

import '../../shared/params/today_event_update_param.dart';
import '../entities/event_entity.dart';

abstract class EventsRepository {
  Future<List<EventEntity>> fetchEventsBasedOnProfile(String id);

  Future<EventEntity> updateOrCreateEvent(String id, CreateOrUpdateEventInput params);

  Future<bool> updateTodayEvent(TodayEventParam params);

  Future<bool> deleteEvent(String profileId, String eventId);

  Future<List<EventEntity>> updateEventList(
      String profileId, List<EventEntity> events);
}
