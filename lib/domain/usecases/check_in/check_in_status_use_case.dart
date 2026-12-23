import 'package:daily_tracker_feature/domain/usecases/require_tracker_result.dart';
import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:daily_tracker_feature/domain/entities/check_in_status_entity.dart';
import 'package:daily_tracker_feature/domain/repository/check_in_status_repo.dart';
import 'package:daily_tracker_feature/domain/repository/profile_cache.dart';
import 'package:daily_tracker_feature/shared/params/user_check_in_params.dart';
import 'package:daily_tracker_feature/shared/utils/event_sorter_converter.dart';
import 'package:fpdart/fpdart.dart';

class CheckInStatusUseCase {
  CheckInStatusUseCase(this._checkInStatusRepository, this._profileCache);

  final CheckInStatusRepository _checkInStatusRepository;
  final ProfileCache _profileCache;

  Future<Either<AppFailure, CheckInStatusEntity>> call() async {
    try {
      final params = UserCheckInParams(_profileCache.profileId);
      final checkInDetails =
          (await _checkInStatusRepository.isCheckedIn(params)).requireValue();

      final events =
          EventSortHelper().getTodaySortedEvent(checkInDetails.events);
      _profileCache.todayEvents = events;

      return Right(
          CheckInStatusEntity(status: checkInDetails.status, events: events));
    } catch (e) {
      return Left(appFailureFrom(e));
    }
  }
}
