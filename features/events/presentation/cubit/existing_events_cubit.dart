import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:sample_latest/features/daily_tracker/domain/entities/event_entity.dart';
import 'package:sample_latest/features/daily_tracker/domain/usecases/delete_event_usecase.dart';
import 'package:sample_latest/features/daily_tracker/domain/usecases/events_usecase.dart';
import 'package:sample_latest/features/daily_tracker/domain/usecases/update_events_order_usecase.dart';
import 'package:sample_latest/global_variables.dart';

import '../../../../../../core/mixins/date_formats.dart';
import '../../../../domain/usecases/create_update_event_usecase.dart';
import '../../../../domain/usecases/update_today_event_useCase.dart';
import '../../../greetings/presentation/cubit/check_in_status_cubit.dart';

part 'existing_events_state.dart';

class ExistingEventsCubit extends Cubit<ExistingEventsState> with DateFormats {
  final ExistingEventsUseCase eventsUseCase;

  final CreateUpdateEventUseCase _createUpdateEventUseCase;

  final DeleteEventUseCase _deleteEventUseCase;

  final UpdateExitingEventsOrderUseCase _updateEventsOrderUseCase;

  ExistingEventsCubit(this.eventsUseCase, this._createUpdateEventUseCase,
      this._deleteEventUseCase, this._updateEventsOrderUseCase)
      : super(ExistingEventsStateLoading());

  Future<void> loadEventsBasedOnTheProfile() async {
    emit(ExistingEventsStateLoading());

    var res = await eventsUseCase.call();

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
    navigatorKey.currentContext?.loaderOverlay.show();
    var res = await _createUpdateEventUseCase.call(event);
    res.fold((failure) {
      navigatorKey.currentContext?.loaderOverlay.hide();
      completer.complete();
      print(failure);
    }, (e) {
      completer.complete(e.updatedEvent);
      navigatorKey.currentContext?.loaderOverlay.hide();
      emit(ExistingEventsStateLoaded(e.userEvents));
    });

    return await completer.future;
  }

  void updateEventsOrder(List<EventEntity> events) async {
    ///set rank
    for (var i = 0; i < events.length; i++) {
      events[i].rank = i;
    }

    var res = await _updateEventsOrderUseCase.call(events);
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
        print(failure);
        // loadEventsBasedOnTheProfile(); // Revert on failure
      },
    );
  }

  Future<void> deleteEvent(EventEntity selectedEvent) async {
    navigatorKey.currentContext?.loaderOverlay.show();
    var res = await _deleteEventUseCase.call(selectedEvent.id!);
    res.fold((events) {
      navigatorKey.currentContext?.loaderOverlay.hide();
      emit(ExistingEventsStateLoaded(events));
    }, (error) {
      navigatorKey.currentContext?.loaderOverlay.hide();
    });
  }
}
