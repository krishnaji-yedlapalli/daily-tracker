import 'package:daily_tracker_feature/domain/entities/event_entity.dart';

import '../../shared/params/user_check_in_params.dart';
import '../entities/check_in_status_entity.dart';

abstract class CheckInStatusRepository {
  Future<CheckInStatusEntity> isCheckedIn(UserCheckInParams params);

  Future<List<EventEntity>> submitUserCheckIn(UserCheckInParams params);
}
