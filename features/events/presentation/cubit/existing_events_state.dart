part of 'existing_events_cubit.dart';


sealed class ExistingEventsState extends Equatable {
  const ExistingEventsState();
}

class ExistingEventsStateLoading extends ExistingEventsState {
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class ExistingEventsStateLoaded extends ExistingEventsState {

  final List<EventEntity> events;

  const ExistingEventsStateLoaded(this.events);

  @override
  // TODO: implement props
  List<Object?> get props => [events];
}
