import 'package:daily_tracker_feature/domain/usecases/require_tracker_result.dart';
import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:app_core/core/mixins/date_formats.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/domain/repository/check_in_status_repo.dart';
import 'package:daily_tracker_feature/domain/repository/profile_cache.dart';
import 'package:daily_tracker_feature/shared/params/user_check_in_params.dart';
import 'package:fpdart/fpdart.dart';

class PerformUserCheckInUseCase with DateFormats {
  PerformUserCheckInUseCase(this._checkInStatusRepository, this._profileCache);

  final CheckInStatusRepository _checkInStatusRepository;
  final ProfileCache _profileCache;

  Future<Either<AppFailure, List<EventEntity>>> call() async {
    try {

      final params = UserCheckInParams(
          _profileCache.profileId);
      final events = (await _checkInStatusRepository.submitUserCheckIn(params)).requireValue();
      _profileCache.todayEvents = events;

      return Right(events);
    } catch (e) {
      return Left(appFailureFrom(e));
    }
  }
}
