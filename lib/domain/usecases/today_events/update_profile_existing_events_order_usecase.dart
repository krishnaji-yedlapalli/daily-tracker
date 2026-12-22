import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:daily_tracker_feature/domain/repository/events_repository.dart';
import 'package:daily_tracker_feature/domain/repository/profile_cache.dart';
import 'package:fpdart/fpdart.dart';

class UpdateProfileExistingEventsOrderUseCase {
  UpdateProfileExistingEventsOrderUseCase(this._repository, this._profileCache);

  final EventsRepository _repository;
  final ProfileCache _profileCache;

  Future<Either<AppFailure, bool>> call(
      String eventId, int rank) async {
    try {
      return await _repository.updateEventRank(_profileCache.profileId, eventId, rank);
    } catch (e) {
      return Left(appFailureFrom(e));
    }
  }
}
