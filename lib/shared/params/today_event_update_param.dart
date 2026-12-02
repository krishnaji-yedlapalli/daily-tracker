import '../../domain/entities/event_entity.dart';

class TodayEventParam {
  final String profileId;
  final EventEntity event;

  TodayEventParam(this.profileId, this.event);
}
