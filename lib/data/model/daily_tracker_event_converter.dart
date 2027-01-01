import 'package:daily_tracker_feature/domain/entities/event_entity.dart';

import 'daily_tracker_event_model.dart';

/// Converts a [DailyTrackerEventModel] (the data layer's representation of
/// an event, built from API JSON) into an [EventEntity] (the domain
/// representation used throughout the app).
class DailyTrackerEventConverter {
  static EventEntity toEntity(DailyTrackerEventModel model) {
    return EventEntity(
      id: model.id,
      eventType: model.eventType,
      title: model.title,
      description: model.description,
      selectedDateTime: model.selectedDateTime,
      actionCheckList: model.actionCheckList,
      startDateTime: model.startDateTime,
      endDateTime: model.endDateTime,
      cutOffTime: model.cutOffTime,
      warningMessage: model.warningMessage,
      status: model.status,
      rank: model.rank,
    );
  }
}
