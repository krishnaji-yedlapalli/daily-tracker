import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:app_core/core/routing/navigation_keys.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';

import 'package:app_core/core/mixins/date_formats.dart';
import 'package:app_core/core/utils/enums_type_def.dart';
import '../../../../domain/usecases/today_events/add_new_event_to_today_events_usecase.dart';
import '../../../../domain/usecases/today_events/update_today_event_use_case.dart';

part 'today_event_cubit_state.dart';

class TodayEventsCubit extends Cubit<TodayEventsState> with DateFormats {
  final UpdateTodayEventUseCase _updateTodayEventUseCase;

  final AddNewEventToTodayEventUseCase _addNewEventToTodayEventUseCase;

  TodayEventsCubit(
    this._updateTodayEventUseCase,
    this._addNewEventToTodayEventUseCase,
  ) : super(TodayEventsStateLoading());

  loadTodayEvents(List<EventEntity> events) {
    final segregatedEvents = _categorizedEvents(events);
    emit(TodayEventsStateLoaded(
        events: events, categorizedEvents: segregatedEvents));
  }

  // void editTodayEventDetails(EventEntity event) async {
  //   NavigationKeys.navigatorKey.currentContext?.loaderOverlay.show();
  //   final res =
  //       await _updateTodayEventUseCase.call(currentDateInFormatted, event);
  //   res.fold((failure) {
  //     NavigationKeys.navigatorKey.currentContext?.loaderOverlay.hide();
  //   }, (events) {
  //     NavigationKeys.navigatorKey.currentContext?.loaderOverlay.hide();
  //     final segregatedEvents = _categorizedEvents(events);
  //     emit(TodayEventsStateLoaded(
  //         events: events, categorizedEvents: segregatedEvents));
  //   });
  // }

  void addNewEvent(EventEntity event) async {
    final res = await _addNewEventToTodayEventUseCase.call(
        currentDateInFormatted, event);
    res.fold((failure) {
      // print(failure);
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
    //     // print(failure);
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
      ..endDateTime = DateTime.now();
    updateTodayEventDetails(eventToUpdate);
  }

  void onSkipEvent(EventEntity eventToUpdate) {
    eventToUpdate.status = EventStatus.skip.name;
    updateTodayEventDetails(eventToUpdate);
  }

  void onInProgressEvent(EventEntity eventToUpdate) {
    eventToUpdate
      ..status = EventStatus.inProgress.name
      ..startDateTime = DateTime.now();
    updateTodayEventDetails(eventToUpdate);
  }

  Future<void> updateTodayEventDetails(EventEntity selectedEvent) async {
    final params = UpdateTodayEventParams(id: selectedEvent.id!, status: selectedEvent.status, startDateTime: selectedEvent.startDateTime?.millisecondsSinceEpoch, endDateTime: selectedEvent.endDateTime?.millisecondsSinceEpoch);
    final res = await _updateTodayEventUseCase.call(
        currentDateInFormatted, params);

    res.fold((failure) {
      // print(failure);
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
