part of 'today_events_cubit.dart';

typedef CategorizedEvents = ({
  List<EventEntity> reminders,
  List<EventEntity> actions
});

sealed class TodayEventsState extends Equatable {
  const TodayEventsState();
}

class TodayEventsStateLoading extends TodayEventsState {
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class TodayEventsStateLoaded extends TodayEventsState {
  final List<EventEntity> events;
  final CategorizedEvents categorizedEvents;

  const TodayEventsStateLoaded(
      {required this.events, required this.categorizedEvents});

  @override
  // TODO: implement props
  List<Object?> get props =>
      [categorizedEvents.reminders, categorizedEvents.actions];
}
