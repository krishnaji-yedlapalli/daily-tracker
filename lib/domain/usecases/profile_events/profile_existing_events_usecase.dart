import 'package:daily_tracker_feature/domain/usecases/require_tracker_result.dart';
import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/domain/repository/events_repository.dart';
import 'package:daily_tracker_feature/domain/repository/profile_cache.dart';
import 'package:daily_tracker_feature/shared/utils/event_sorter_converter.dart';
import 'package:fpdart/fpdart.dart';

class ProfileExistingEventsUseCase {
  ProfileExistingEventsUseCase(this._repository, this._profileCache);

  final EventsRepository _repository;
  final ProfileCache _profileCache;

  Future<Either<AppFailure, List<EventEntity>>> call(
      {bool onlyTodayEvents = true}) async {
    try {
      final events =
          (await _repository.fetchEventsBasedOnProfile(_profileCache.profileId)).requireValue();

      var existingEvents = events;
      if (onlyTodayEvents) {
        existingEvents = EventSortHelper().getTodaySortedEvent(events);
      }else{
         existingEvents.sort((a, b) {
      final aRank = a.rank ?? 999999;
      final bRank = b.rank ?? 999999;
      return aRank.compareTo(bRank);
    });
      }

      _profileCache.userEvents = existingEvents;
      return Right(existingEvents);
    } catch (e) {
      return Left(appFailureFrom(e));
    }
  }
}
