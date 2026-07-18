part of 'profile_events_cubit.dart';

sealed class ProfileEventsState extends Equatable {
  const ProfileEventsState();
}

class ExistingEventsStateLoading extends ProfileEventsState {
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class ExistingEventsStateLoaded extends ProfileEventsState {
  final List<EventEntity> events;

  const ExistingEventsStateLoaded(this.events);

  @override
  // TODO: implement props
  List<Object?> get props => [events];
}
