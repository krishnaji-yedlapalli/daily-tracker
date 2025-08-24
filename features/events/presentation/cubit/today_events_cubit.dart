import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:sample_latest/features/daily_tracker/domain/entities/event_entity.dart';
import 'package:sample_latest/features/daily_tracker/domain/usecases/delete_event_usecase.dart';
import 'package:sample_latest/features/daily_tracker/domain/usecases/events_usecase.dart';
import 'package:sample_latest/features/daily_tracker/domain/usecases/update_events_order_usecase.dart';
import 'package:sample_latest/global_variables.dart';

import '../../../../../../core/mixins/date_formats.dart';
import '../../../../../../core/utils/enums_type_def.dart';
import '../../../../domain/usecases/create_update_event_usecase.dart';
import '../../../../domain/usecases/update_today_event_useCase.dart';
import '../../../greetings/presentation/cubit/check_in_status_cubit.dart';

part 'today_event_cubit_state.dart';

class TodayEventsCubit extends Cubit<TodayEventsState> with DateFormats {

  final EventsUseCase eventsUseCase;

  final CreateUpdateEventUseCase _createUpdateEventUseCase;

  final UpdateTodayEventUseCase _todayEventUseCase;

  final DeleteEventUseCase _deleteEventUseCase;

  final UpdateEventsOrderUseCase _updateEventsOrderUseCase;

  final UpdateTodayEventUseCase _updateTodayEventUseCase;

  TodayEventsCubit(
      this.eventsUseCase,
      this._createUpdateEventUseCase,
      this._todayEventUseCase,
      this._deleteEventUseCase,
      this._updateEventsOrderUseCase,
      this._updateTodayEventUseCase,
      )
      : super(TodayEventsStateLoading());

  loadTodayEvents(List<EventEntity> events){

    final segregatedEvents = _categorizedEvents(events);
    emit(TodayEventsStateLoaded(events: events, categorizedEvents: segregatedEvents));
  }

  void editTodayEventDetails(EventEntity event) async {
    navigatorKey.currentContext?.loaderOverlay.show();
    var res = await _updateTodayEventUseCase.call(currentDateInFormatted,event);
    res.fold((failure) {
      print(failure);
      navigatorKey.currentContext?.loaderOverlay.hide();
    }, (events) {
      navigatorKey.currentContext?.loaderOverlay.hide();
      final segregatedEvents = _categorizedEvents(events);
      emit(TodayEventsStateLoaded(events: events, categorizedEvents: segregatedEvents));    });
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

  void onPerformAction(EventActionType actionType, EventEntity eventToUpdate){

    switch(actionType){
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

  void onCompleteEvent(EventEntity eventToUpdate){
    eventToUpdate
      ..status = EventStatus.completed.name
      ..endDateTime = DateTime.now().millisecondsSinceEpoch;
    updateTodayEventDetails(eventToUpdate);
}

  void onSkipEvent(EventEntity eventToUpdate){
    eventToUpdate.status = EventStatus.skip.name;
    updateTodayEventDetails(eventToUpdate);
  }

  void onInProgressEvent(EventEntity eventToUpdate){
    eventToUpdate..status = EventStatus.inProgress.name
    ..startDateTime = DateTime.now().millisecondsSinceEpoch;
    updateTodayEventDetails(eventToUpdate);
  }

  Future<void> updateTodayEventDetails(EventEntity selectedEvent) async {
   final res = await _todayEventUseCase.call(currentDateInFormatted, selectedEvent);

   res.fold((failure) {
     print(failure);
   }, (events) {
     final segregatedEvents = _categorizedEvents(events);
     emit(TodayEventsStateLoaded(events: events, categorizedEvents: segregatedEvents));
  });
  }

  CategorizedEvents _categorizedEvents(List<EventEntity> events){
    final reminders  = events
        .where((e) => e.eventType != EventDayType.action.name)
        .toList();
    final actions = events
        .where((e) => e.eventType == EventDayType.action.name)
        .toList();

    return (reminders: reminders, actions: actions);
  }
}
