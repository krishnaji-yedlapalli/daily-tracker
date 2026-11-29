import 'package:app_core/analytics_exception_handler/exception_handler.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/domain/repository/events_repository.dart';
import 'package:daily_tracker_feature/domain/repository/profile_cache.dart';
import 'package:fpdart/fpdart.dart';

class UpdateProfileExistingEventsOrderUseCase {
  UpdateProfileExistingEventsOrderUseCase(this._repository, this._profileCache);

  final EventsRepository _repository;
  final ProfileCache _profileCache;

  Future<Either<bool, ErrorDetails>> call(
      String eventId, int rank) async {
    try {
      return Left(
          await _repository.updateEventRank(_profileCache.profileId, eventId, rank));
    } catch (e, s) {
      return Right(ExceptionHandler().handleException(e, s));
    }
  }
}
