import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:sample_latest/features/daily_tracker/domain/entities/event_entity.dart';
import 'package:sample_latest/features/daily_tracker/domain/usecases/profile_events/delete_event_usecase.dart';
import 'package:sample_latest/features/daily_tracker/domain/usecases/today_events/update_profile_existing_events_order_usecase.dart';
import 'package:sample_latest/core/routing/navigation_keys.dart';
import 'package:sample_latest/core/mixins/date_formats.dart';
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
      (failure) {
        // Handle the left (error) case here
        // emit(CheckInStatusFailed(failure.message));
      },
      (events) {
        emit(ExistingEventsStateLoaded(events));
      },
    );
  }

  Future<EventEntity?> createOrUpdateEvent(EventEntity event) async {
    final completer = Completer<EventEntity?>();
    NavigationKeys.navigatorKey.currentContext?.loaderOverlay.show();
    final res = await _createUpdateEventUseCase.call(event);
    res.fold((failure) {
      completer.complete();
      NavigationKeys.navigatorKey.currentContext?.loaderOverlay.hide();
      // print(failure);
    }, (e) {
      completer.complete(e.updatedEvent);
      NavigationKeys.navigatorKey.currentContext?.loaderOverlay.hide();
      emit(ExistingEventsStateLoaded(e.userEvents));
    });

    return await completer.future;
  }

  void updateEventsOrder(List<EventEntity> events) async {
    ///set rank
    for (var i = 0; i < events.length; i++) {
      events[i].rank = i;
    }

    final res = await _updateEventsOrderUseCase.call(events);
    res.fold(
      (updatedEvents) {
        updatedEvents.sort((a, b) {
          final aRank = a.rank ?? 999999;
          final bRank = b.rank ?? 999999;
          return aRank.compareTo(bRank);
        });
        emit(ExistingEventsStateLoaded(updatedEvents));
      },
      (failure) {
        // print(failure);
        // loadEventsBasedOnTheProfile(); // Revert on failure
      },
    );
  }

  Future<void> deleteEvent(EventEntity selectedEvent) async {
    NavigationKeys.navigatorKey.currentContext?.loaderOverlay.show();
    final res = await _deleteEventUseCase.call(selectedEvent.id!);
    res.fold((events) {
      NavigationKeys.navigatorKey.currentContext?.loaderOverlay.hide();
      emit(ExistingEventsStateLoaded(events));
    }, (error) {
      NavigationKeys.navigatorKey.currentContext?.loaderOverlay.hide();
    });
  }
}
