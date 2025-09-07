import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:sample_latest/features/daily_tracker/domain/entities/event_entity.dart';
import 'package:sample_latest/features/daily_tracker/domain/usecases/profile_events/profile_existing_events_usecase.dart';
import 'package:sample_latest/features/daily_tracker/domain/usecases/today_events/update_profile_existing_events_order_usecase.dart';
import 'package:sample_latest/global_variables.dart';

import '../../../../../../core/mixins/date_formats.dart';
import '../../../../../../core/utils/enums_type_def.dart';
import '../../../../domain/usecases/today_events/add_new_event_to_today_events_usecase.dart';
import '../../../../domain/usecases/today_events/update_today_event_useCase.dart';

part 'today_event_cubit_state.dart';

class TodayEventsCubit extends Cubit<TodayEventsState> with DateFormats {
  final UpdateProfileExistingEventsOrderUseCase _updateEventsOrderUseCase;

  final UpdateTodayEventUseCase _updateTodayEventUseCase;

  final AddNewEventToTodayEventUseCase _addNewEventToTodayEventUseCase;

  TodayEventsCubit(
    this._updateEventsOrderUseCase,
    this._updateTodayEventUseCase,
    this._addNewEventToTodayEventUseCase,
  ) : super(TodayEventsStateLoading());

  loadTodayEvents(List<EventEntity> events) {
    final segregatedEvents = _categorizedEvents(events);
    emit(TodayEventsStateLoaded(
        events: events, categorizedEvents: segregatedEvents));
  }

  void editTodayEventDetails(EventEntity event) async {
    navigatorKey.currentContext?.loaderOverlay.show();
    var res =
        await _updateTodayEventUseCase.call(currentDateInFormatted, event);
    res.fold((failure) {
      print(failure);
      navigatorKey.currentContext?.loaderOverlay.hide();
    }, (events) {
      navigatorKey.currentContext?.loaderOverlay.hide();
      final segregatedEvents = _categorizedEvents(events);
      emit(TodayEventsStateLoaded(
          events: events, categorizedEvents: segregatedEvents));
    });
  }

  void addNewEvent(EventEntity event) async {
    var res = await _addNewEventToTodayEventUseCase.call(
        currentDateInFormatted, event);
    res.fold((failure) {
      print(failure);
    }, (events) {
      final segregatedEvents = _categorizedEvents(events);
      emit(TodayEventsStateLoaded(
          events: events, categorizedEvents: segregatedEvents));
    });
  }

  void updateEvents() async {
    // var res = await _updateEventsOrderUseCase.call(events);
    // res.fold(
    //   (updatedEvents) {
    //     emit(TodayEventsStateLoaded(updatedEvents));
    //   },
    //   (failure) {
    //     print(failure);
    //     // loadEventsBasedOnTheUser(); // Revert on failure
    //   },
    // );
  }

  void onPerformAction(EventActionType actionType, EventEntity eventToUpdate) {
    switch (actionType) {
      case EventActionType.edit:
        // TODO: Handled before this method call.
        throw UnimplementedError();
      case EventActionType.completed:
        onCompleteEvent(eventToUpdate);
      case EventActionType.skip:
        onSkipEvent(eventToUpdate);
      case EventActionType.inProgress:
        onInProgressEvent(eventToUpdate);
    }

    // if(state is TodayEventsStateLoaded){
    //   emit(state);
    // }
  }

  void onCompleteEvent(EventEntity eventToUpdate) {
    eventToUpdate
      ..status = EventStatus.completed.name
      ..endDateTime = DateTime.now().millisecondsSinceEpoch;
    updateTodayEventDetails(eventToUpdate);
  }

  void onSkipEvent(EventEntity eventToUpdate) {
    eventToUpdate.status = EventStatus.skip.name;
    updateTodayEventDetails(eventToUpdate);
  }

  void onInProgressEvent(EventEntity eventToUpdate) {
    eventToUpdate
      ..status = EventStatus.inProgress.name
      ..startDateTime = DateTime.now().millisecondsSinceEpoch;
    updateTodayEventDetails(eventToUpdate);
  }

  Future<void> updateTodayEventDetails(EventEntity selectedEvent) async {
    final res = await _updateTodayEventUseCase.call(
        currentDateInFormatted, selectedEvent);

    res.fold((failure) {
      print(failure);
    }, (events) {
      final segregatedEvents = _categorizedEvents(events);
      emit(TodayEventsStateLoaded(
          events: events, categorizedEvents: segregatedEvents));
    });
  }

  CategorizedEvents _categorizedEvents(List<EventEntity> events) {
    final reminders =
        events.where((e) => e.eventType != EventDayType.action.name).toList();
    final actions =
        events.where((e) => e.eventType == EventDayType.action.name).toList();

    return (reminders: reminders, actions: actions);
  }
}
