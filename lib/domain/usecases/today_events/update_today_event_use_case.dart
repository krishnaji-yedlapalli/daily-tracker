import 'package:daily_tracker_feature/domain/usecases/require_tracker_result.dart';
import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/domain/repository/events_repository.dart';
import 'package:daily_tracker_feature/domain/repository/profile_cache.dart';
import 'package:daily_tracker_feature/shared/utils/event_sorter_converter.dart';
import 'package:fpdart/fpdart.dart';

class UpdateTodayEventUseCase {
  UpdateTodayEventUseCase(this._eventsRepository, this._profileCache);

  final EventsRepository _eventsRepository;
  final ProfileCache _profileCache;

  Future<Either<AppFailure, List<EventEntity>>> call(
      String date, UpdateTodayEventParams eventParams) async {
    try {

      final updatedEvent = (await _eventsRepository.updateTodayEvent(eventParams)).requireValue();

       final updatedEvents = List<EventEntity>.from(_profileCache.todayEvents);
      final index = updatedEvents.indexWhere((e) => e.id == eventParams.id);
      if (index != -1) updatedEvents[index] = updatedEvent;

      final sorted = EventSortHelper().getTodaySortedEvent(updatedEvents);
      _profileCache.todayEvents = sorted;

      return Right(sorted);
    } catch (e) {
      return Left(appFailureFrom(e));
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
