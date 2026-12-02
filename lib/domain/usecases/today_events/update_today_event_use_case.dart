import 'package:app_core/analytics_exception_handler/exception_handler.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/domain/repository/events_repository.dart';
import 'package:daily_tracker_feature/domain/repository/profile_cache.dart';
import 'package:daily_tracker_feature/shared/utils/event_sorter_converter.dart';
import 'package:fpdart/fpdart.dart';

class UpdateTodayEventUseCase {
  UpdateTodayEventUseCase(this._eventsRepository, this._profileCache);

  final EventsRepository _eventsRepository;
  final ProfileCache _profileCache;

  Future<Either<ErrorDetails, List<EventEntity>>> call(
      String date, UpdateTodayEventParams eventParams) async {
    try {

      final updatedEvent = await _eventsRepository.updateTodayEvent(eventParams);

       final updatedEvents = List<EventEntity>.from(_profileCache.todayEvents);
      final index = updatedEvents.indexWhere((e) => e.id == eventParams.id);
      if (index != -1) updatedEvents[index] = updatedEvent;

      final sorted = EventSortHelper().getTodaySortedEvent(updatedEvents);
      _profileCache.todayEvents = sorted;

      return Right(sorted);
    } catch (e, s) {
      return Left(ExceptionHandler().handleException(e, s));
    }
  }
}

class UpdateTodayEventParams {
  final String id;
  final String status;
  final int? startDateTime;
  final int? endDateTime;

  UpdateTodayEventParams({required this.id, required this.status, this.startDateTime, this.endDateTime});
}
