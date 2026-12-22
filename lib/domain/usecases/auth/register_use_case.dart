import 'package:daily_tracker_feature/domain/usecases/require_tracker_result.dart';
import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:fpdart/fpdart.dart';

import '../../../shared/params/create_user_params.dart';
import '../../repository/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository _authRepository;

  RegisterUseCase(this._authRepository);

  Future<Either<AppFailure, bool>> call(CreateUserParams params) async {
    try {
      // final res = 
      (await _authRepository.registerUser(params)).requireValue();
      // await _sessionRepository.storeLoginDetails(res);
      return const Right(true);
    } catch (e) {
      return Left(appFailureFrom(e));
    }
  }
}
