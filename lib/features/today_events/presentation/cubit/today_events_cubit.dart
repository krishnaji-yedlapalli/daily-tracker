import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:app_core/core/services/cut_off_announcement_service.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';

import 'package:app_core/core/mixins/date_formats.dart';
import 'package:app_core/core/utils/enums_type_def.dart';
import '../../../../domain/repository/profile_cache.dart';
import '../../../../domain/usecases/today_events/add_new_event_to_today_events_usecase.dart';
import '../../../../domain/usecases/today_events/update_today_event_use_case.dart';
import '../../../../core/analytics/daily_tracker_analytics.dart';
import 'cut_off_announcer.dart';

part 'today_event_cubit_state.dart';

class TodayEventsCubit extends Cubit<TodayEventsState> with DateFormats {
  final UpdateTodayEventUseCase _updateTodayEventUseCase;
  final AddNewEventToTodayEventUseCase _addNewEventToTodayEventUseCase;
  final DailyTrackerAnalytics _analytics;

  /// Speaks cut-off warnings for the dashboard visit that is currently open.
  late final CutOffAnnouncer _announcer;

  TodayEventsCubit(
    this._updateTodayEventUseCase,
    this._addNewEventToTodayEventUseCase,
    CutOffAnnouncementService announcementService,
    ProfileCache profileCache,
    this._analytics,
  ) : super(TodayEventsStateLoading()) {
    _announcer = CutOffAnnouncer(
      announcementService: announcementService,
      profileCache: profileCache,
      currentEvents: () {
        final currentState = state;
        return currentState is TodayEventsStateLoaded
            ? currentState.events
            : null;
      },
    );
  }

  /// Emits [events] as today's list. This does not touch cut-off monitoring,
  /// so it is safe to call whenever the list changes.
  void loadTodayEvents(List<EventEntity> events) {
    final segregatedEvents = _categorizedEvents(events);
    emit(TodayEventsStateLoaded(
        events: events, categorizedEvents: segregatedEvents));
  }

  /// Starts cut-off announcements for one dashboard visit. Returns a token to
  /// pass to [stopCutOffMonitoring]. See [CutOffAnnouncer.start].
  int startCutOffMonitoring() => _announcer.start();

  /// Stops cut-off announcements and silences any message being spoken. See
  /// [CutOffAnnouncer.stop].
  void stopCutOffMonitoring([int? token]) => _announcer.stop(token);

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
      _logTaskStatusChange(selectedEvent);
      final segregatedEvents = _categorizedEvents(events);
      emit(TodayEventsStateLoaded(
          events: events, categorizedEvents: segregatedEvents));
    });
  }

  void _logTaskStatusChange(EventEntity event) {
    if (event.status == EventStatus.inProgress.name) {
      _analytics.logTaskStarted(event.eventType);
    } else if (event.status == EventStatus.completed.name) {
      _analytics.logTaskCompleted(event.eventType);
    } else if (event.status == EventStatus.skip.name) {
      _analytics.logTaskSkipped(event.eventType);
    }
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
    _announcer.dispose();
    return super.close();
  }
}
