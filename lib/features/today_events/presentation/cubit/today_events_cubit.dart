import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:app_core/core/services/cut_off_announcement_service.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';

import 'package:app_core/core/mixins/date_formats.dart';
import 'package:app_core/core/utils/enums_type_def.dart';
import '../../../../domain/usecases/today_events/add_new_event_to_today_events_usecase.dart';
import '../../../../domain/usecases/today_events/update_today_event_use_case.dart';

part 'today_event_cubit_state.dart';

class TodayEventsCubit extends Cubit<TodayEventsState> with DateFormats {
  final UpdateTodayEventUseCase _updateTodayEventUseCase;
  final AddNewEventToTodayEventUseCase _addNewEventToTodayEventUseCase;
  final CutOffAnnouncementService _announcementService;

  Timer? _cronTimer;

  /// Tracks event IDs that have already been announced in the current session
  /// so the warning message is spoken at most once per event per session.
  final Set<String> _announcedEventIds = {};

  TodayEventsCubit(
    this._updateTodayEventUseCase,
    this._addNewEventToTodayEventUseCase,
    this._announcementService,
  ) : super(TodayEventsStateLoading());

  void loadTodayEvents(List<EventEntity> events) {
    final segregatedEvents = _categorizedEvents(events);
    emit(TodayEventsStateLoaded(
        events: events, categorizedEvents: segregatedEvents));

    // Reset and restart the cron each time events are (re)loaded.
    _cronTimer?.cancel();
    _announcedEventIds.clear();

    // Check immediately for already-overdue events, then poll every minute.
    _checkCutOffs();
    _cronTimer =
        Timer.periodic(const Duration(minutes: 1), (_) => _checkCutOffs());
  }

  /// Iterates today's events and speaks the warning message for any pending
  /// event whose cut-off time-of-day has passed and has not yet been announced.
  void _checkCutOffs() async {
    final now = TimeOfDay.now();
    final currentState = state;
    if (currentState is! TodayEventsStateLoaded) return;

    for (final event in currentState.events) {
      if (event.status != EventStatus.pending.name) continue;
      if (event.cutOffTime == null) continue;
      if (!(event.warningMessage?.isNotEmpty ?? false)) continue;
      if (_announcedEventIds.contains(event.id)) continue;

      final cutOff = TimeOfDay.fromDateTime(event.cutOffTime!);

      // Compare hour and minute only — ignore the date.
      final nowInMinutes = now.hour * 60 + now.minute;
      final cutOffInMinutes = cutOff.hour * 60 + cutOff.minute;

      if (nowInMinutes >= cutOffInMinutes && nowInMinutes < cutOffInMinutes + 10) {
        _announcedEventIds.add(event.id!);
        await Future.delayed(const Duration(seconds: 2));
        _announcementService.speak(event.warningMessage!);
      }
    }
  }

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
    final params = UpdateTodayEventParams(
        id: selectedEvent.id!,
        status: selectedEvent.status,
        startDateTime: selectedEvent.startDateTime?.millisecondsSinceEpoch,
        endDateTime: selectedEvent.endDateTime?.millisecondsSinceEpoch);
    final res =
        await _updateTodayEventUseCase.call(currentDateInFormatted, params);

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

  @override
  Future<void> close() {
    _cronTimer?.cancel();
    _announcementService.dispose();
    return super.close();
  }
}
