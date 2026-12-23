import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/domain/repository/profile_cache.dart';
import 'package:daily_tracker_feature/shared/utils/event_sorter_converter.dart';
import 'package:fpdart/fpdart.dart';

class AddNewEventToTodayEventUseCase {
  AddNewEventToTodayEventUseCase(this._profileCache);

  final ProfileCache _profileCache;

  Future<Either<AppFailure, List<EventEntity>>> call(
      String date, EventEntity event) async {
    try {
      final updatedEvents = List<EventEntity>.from(_profileCache.todayEvents)
        ..add(event);

      final sorted = EventSortHelper().getTodaySortedEvent(updatedEvents);
      _profileCache.todayEvents = sorted;

      return Right(sorted);
    } catch (e) {
      return Left(appFailureFrom(e));
    }
  }
}
