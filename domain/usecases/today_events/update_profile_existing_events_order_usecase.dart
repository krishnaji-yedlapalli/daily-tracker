import 'package:fpdart/fpdart.dart';
import 'package:sample_latest/analytics_exception_handler/exception_handler.dart';
import 'package:sample_latest/features/daily_tracker/domain/entities/event_entity.dart';
import 'package:sample_latest/features/daily_tracker/domain/repository/events_repository.dart';
import 'package:sample_latest/features/daily_tracker/shared/models/profiles_executed_task.dart';

import '../../../../../core/data/utils/service_enums_typedef.dart';
import '../../../shared/models/profile_executed_task.dart';

class UpdateProfileExistingEventsOrderUseCase {
  final EventsRepository repository;

  final ProfileExecutedTask profileExecutedTask;

  UpdateProfileExistingEventsOrderUseCase(
      this.repository, this.profileExecutedTask);

  Future<Either<List<EventEntity>, ErrorDetails>> call(
      List<EventEntity> events) async {
    try {
      return Left(await repository.updateEventList(
          profileExecutedTask.profileId, events));
    } catch (e, s) {
      return Right(ExceptionHandler().handleException(e, s));
    }
  }
}
