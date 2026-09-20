import 'package:app_core/analytics_exception_handler/exception_handler.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';
import 'package:daily_tracker_feature/domain/repository/session_repository.dart';
import 'package:fpdart/fpdart.dart';

import '../../../shared/params/user_credentails.dart';
import '../../repository/auth_repository.dart';

class AuthUseCase {
  final AuthRepository _authRepository;
  final SessionRepository _sessionRepository;

  AuthUseCase(this._authRepository, this._sessionRepository);

  Future<Either<bool, ErrorDetails>> call(String email, String pwd) async {
    try {
      final params = UserCredentialsParams(email, pwd);
      final res = await _authRepository.validateTheUserLoginCredentials(params);
      await _sessionRepository.storeLoginDetails(res);
      return const Left(true);
    } catch (e, s) {
      return Right(ExceptionHandler().handleException(e, s));
    }
  }
}
