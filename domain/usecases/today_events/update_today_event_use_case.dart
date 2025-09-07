import 'package:fpdart/fpdart.dart';
import 'package:sample_latest/core/data/utils/service_enums_typedef.dart';
import 'package:sample_latest/features/daily_tracker/shared/models/profile_executed_task.dart';

import '../../../../../analytics_exception_handler/exception_handler.dart';
import '../../../shared/params/today_event_update_param.dart';
import '../../../shared/utils/event_sorter_converter.dart';
import '../../entities/event_entity.dart';
import '../../repository/events_repository.dart';

class UpdateTodayEventUseCase {
  UpdateTodayEventUseCase(this._eventRepositoryImpl, this.profileExecutedTask);

  final EventsRepository _eventRepositoryImpl;

  final ProfileExecutedTask profileExecutedTask;

  Future<Either<ErrorDetails, List<EventEntity>>> call(
      String date, EventEntity event) async {
    try {
      final params =
          TodayEventParam(profileExecutedTask.profileId, event, date);
      final index =
          profileExecutedTask.todayEvents.indexWhere((e) => e.id == event.id);
      if (index != -1) {
        profileExecutedTask.todayEvents[index] = event;
      }

      await _eventRepositoryImpl.updateTodayEvent(params);

      final todayEvents = EventSortHelper()
          .getTodaySortedEvent(profileExecutedTask.todayEvents);
      profileExecutedTask.todayEvents = todayEvents;

      return Right(todayEvents);
    } catch (e, s) {
      return Left(ExceptionHandler().handleException(e, s));
    }
  }
}
