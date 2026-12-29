import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';

import 'package:app_core/core/mixins/date_formats.dart';
import 'package:app_core/core/mixins/helper_methods.dart';
import 'package:app_core/core/utils/enums_type_def.dart';
import '../../../../domain/repository/profile_cache.dart';
import '../../../../domain/usecases/check_in/check_in_status_use_case.dart';
import '../../../../domain/usecases/check_in/check_in_usecase.dart';
import '../../../../domain/usecases/profile_events/profile_existing_events_usecase.dart';
import '../../../../core/analytics/daily_tracker_analytics.dart';
import 'midnight_reset_watcher.dart';

part 'check_in_status_state.dart';

class CheckInStatusCubit extends Cubit<CheckInStatusState>
    with HelperMethods, DateFormats {
  CheckInStatusCubit(this.statusUseCase, this.performUserCheckInUseCase,
      this.eventsUseCase, this._profileCache, this._analytics)
      : super(const CheckInStatusLoading()) {
    _midnightWatcher = MidnightResetWatcher(onNewDay: _resetForNewDay);
  }

  final CheckInStatusUseCase statusUseCase;

  final PerformUserCheckInUseCase performUserCheckInUseCase;

  final ProfileExistingEventsUseCase eventsUseCase;

  final ProfileCache _profileCache;

  final DailyTrackerAnalytics _analytics;

  /// Returns the dashboard to check-in once the local calendar day changes
  /// while it is showing today's events.
  late final MidnightResetWatcher _midnightWatcher;

  void getCheckInStatus() async {
    emit(const CheckInStatusLoading());

    final checkInStatus = await statusUseCase.call();

    switch (checkInStatus) {
      case Right(value: final checkInDetails):
        if (checkInDetails.status) {
          _midnightWatcher.start();
          emit(CheckInStatusWithChecked(checkInDetails.events));
        } else {
          _midnightWatcher.stop();
          emit(CheckInStatusNotYetChecked(getTimeOfDay()));
        }
      case Left(value: _):
        _midnightWatcher.stop();
        emit(CheckInStatusNotYetChecked(getTimeOfDay()));
    }
  }

  Future<void> checkIn() async {
    final res = await performUserCheckInUseCase.call();

    res.fold((error) {
      print('error');
    }, (events) {
      _midnightWatcher.start();
      _analytics.logCheckIn(eventCount: events.length);
      emit(CheckInStatusWithChecked(events));
    });
  }

  /// Re-checks the local date immediately. No-op unless currently checked
  /// in. Intended for app-resume hooks.
  void checkForNewDay() => _midnightWatcher.checkNow();

  void _resetForNewDay() {
    _profileCache.todayEvents = <EventEntity>[];
    emit(CheckInStatusNotYetChecked(getTimeOfDay()));
  }

  @override
  Future<void> close() {
    _midnightWatcher.stop();
    return super.close();
  }
}
