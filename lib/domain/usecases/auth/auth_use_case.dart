import 'package:fpdart/fpdart.dart';
import 'package:daily_tracker_feature/core/services/session_manager.dart';

import 'package:sample_latest/analytics_exception_handler/exception_handler.dart';
import 'package:sample_latest/core/data/utils/service_enums_typedef.dart';
import '../../../shared/params/user_credentails.dart';
import '../../repository/auth_repository.dart';

class AuthUseCase {
  final AuthRepository _authRepository;
  final SessionManager _sessionManager;

  AuthUseCase(this._authRepository, this._sessionManager);

  Future<Either<bool, ErrorDetails>> call(String email, String pwd) async {
    try {
      final params = UserCredentialsParams(email, pwd);
      final res = await _authRepository.validateTheUserLoginCredentials(params);
      _sessionManager.initialize(res);
      return const Left(true);
    } catch (e, s) {
      return Right(ExceptionHandler().handleException(e, s));
    }
  }
}
