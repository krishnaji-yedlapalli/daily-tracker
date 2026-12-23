import 'package:daily_tracker_feature/domain/usecases/require_tracker_result.dart';
import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:daily_tracker_feature/domain/repository/session_repository.dart';
import 'package:fpdart/fpdart.dart';

import '../../../shared/params/user_credentails.dart';
import '../../repository/auth_repository.dart';

class AuthUseCase {
  final AuthRepository _authRepository;
  final SessionRepository _sessionRepository;

  AuthUseCase(this._authRepository, this._sessionRepository);

  Future<Either<AppFailure, bool>> call(String email, String pwd) async {
    try {
      final params = UserCredentialsParams(email, pwd);
      final res = (await _authRepository.validateTheUserLoginCredentials(params)).requireValue();
      await _sessionRepository.storeLoginDetails(res);
      return const Right(true);
    } catch (e) {
      return Left(appFailureFrom(e));
    }
  }
}
