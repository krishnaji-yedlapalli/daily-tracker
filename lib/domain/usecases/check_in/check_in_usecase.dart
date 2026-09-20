import 'package:app_core/analytics_exception_handler/exception_handler.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';
import 'package:app_core/core/mixins/date_formats.dart';
import 'package:daily_tracker_feature/data/model/action_event.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/domain/repository/check_in_status_repo.dart';
import 'package:daily_tracker_feature/domain/repository/profile_cache.dart';
import 'package:daily_tracker_feature/shared/params/user_check_in_params.dart';
import 'package:fpdart/fpdart.dart';

class PerformUserCheckInUseCase with DateFormats {
  PerformUserCheckInUseCase(this._checkInStatusRepository, this._profileCache);

  final CheckInStatusRepository _checkInStatusRepository;
  final ProfileCache _profileCache;

  Future<Either<ErrorDetails, bool>> call(List<EventEntity> events) async {
    try {
      if (events.isEmpty) {
        events.add(EventEntity(
            id: '63a5d8007d04111490757feeb082f05f',
            eventType: 'everyday',
            title: 'Gym',
            description: 'ready',
            createdDate: 1724945419249,
            selectedDateTime: 1724869800000,
            actionCheckList: [ActionEventModel('chec', true)]));
      }

      final params = UserCheckInParams(
          _profileCache.profileId, events, currentDateInFormatted);
      await _checkInStatusRepository.submitUserCheckIn(params);
      _profileCache.todayEvents = events;

      return const Right(true);
    } catch (e, s) {
      return Left(ExceptionHandler().handleException(e, s));
    }
  }
}
