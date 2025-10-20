import 'package:sample_latest/features/daily_tracker/domain/entities/event_entity.dart';

typedef CategorizedEvents = ({
  List<EventEntity> reminders,
  List<EventEntity> actions
});
