import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/analytics_exception_handler/error_presenter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:app_core/core/routing/navigation_keys.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/domain/usecases/profile_events/delete_event_usecase.dart';
import 'package:daily_tracker_feature/domain/usecases/today_events/update_profile_existing_events_order_usecase.dart';
import 'package:daily_tracker_feature/shared/params/create_or_update_event_input.dart';

import 'package:app_core/core/mixins/date_formats.dart';
import '../../../../domain/usecases/profile_events/create_update_event_usecase.dart';
import '../../../../domain/usecases/profile_events/profile_existing_events_usecase.dart';

part 'profile_events_state.dart';

class ProfileEventsCubit extends Cubit<ProfileEventsState> with DateFormats {
  final ProfileExistingEventsUseCase eventsUseCase;

  final CreateUpdateEventUseCase _createUpdateEventUseCase;

  final DeleteEventUseCase _deleteEventUseCase;

  final UpdateProfileExistingEventsOrderUseCase _updateEventsOrderUseCase;

  ProfileEventsCubit(this.eventsUseCase, this._createUpdateEventUseCase,
      this._deleteEventUseCase, this._updateEventsOrderUseCase)
      : super(ExistingEventsStateLoading());

  Future<void> loadEventsBasedOnTheProfile() async {
    emit(ExistingEventsStateLoading());

    final res = await eventsUseCase.call(onlyTodayEvents: false);

    res.fold(
      (failure) => emit(ExistingEventsStateFailed(failure)),
      (events) {
        emit(ExistingEventsStateLoaded(List.unmodifiable(events)));
      },
    );
  }

  Future<void> createOrUpdateEvent(CreateOrUpdateEventInput input) async {
    NavigationKeys.navigatorKey.currentContext?.loaderOverlay.show();
    final res = await _createUpdateEventUseCase.call(input);
    res.fold((failure) {
      NavigationKeys.navigatorKey.currentContext?.loaderOverlay.hide();
    }, (e) {
      NavigationKeys.navigatorKey.currentContext?.loaderOverlay.hide();
      emit(ExistingEventsStateLoaded(List.unmodifiable(e.userEvents)));
    });
  }

  Future<void> reorderEvents(int oldIndex, int newIndex) async {
    final currentState = state;
    if (currentState is! ExistingEventsStateLoaded) return;

    final reorderedEvents = List<EventEntity>.from(currentState.events);
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final event = reorderedEvents.removeAt(oldIndex);
    reorderedEvents.insert(newIndex, event);

    for (var index = 0; index < reorderedEvents.length; index++) {
      reorderedEvents[index].rank = index;
    }

    emit(ExistingEventsStateLoaded(List.unmodifiable(reorderedEvents)));

    final eventToUpdate = reorderedEvents.firstWhere((e) => e.id == event.id);
    final result = await _updateEventsOrderUseCase.call(
        eventToUpdate.id!, eventToUpdate.rank!);
    result.match((failure) {
      emit(ExistingEventsStateLoaded(currentState.events));
      final context = NavigationKeys.navigatorKey.currentContext;
      if (context != null) ErrorPresenter.presentToast(failure, context);
    }, (_) {});
  }

  Future<void> deleteEvent(EventEntity selectedEvent) async {
    NavigationKeys.navigatorKey.currentContext?.loaderOverlay.show();
    final res = await _deleteEventUseCase.call(selectedEvent.id!);
    res.fold((failure) {
      NavigationKeys.navigatorKey.currentContext?.loaderOverlay.hide();
      final context = NavigationKeys.navigatorKey.currentContext;
      if (context != null) ErrorPresenter.presentToast(failure, context);
    }, (events) {
      NavigationKeys.navigatorKey.currentContext?.loaderOverlay.hide();
      emit(ExistingEventsStateLoaded(List.unmodifiable(events)));
    });
  }
}
