import 'package:app_core/core/data/network/app_failure.dart';
import 'package:fpdart/fpdart.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';

import '../../shared/params/user_check_in_params.dart';
import '../entities/check_in_status_entity.dart';

abstract class CheckInStatusRepository {
  Future<Either<AppFailure, CheckInStatusEntity>> isCheckedIn(UserCheckInParams params);

  Future<Either<AppFailure, List<EventEntity>>> submitUserCheckIn(UserCheckInParams params);
}
