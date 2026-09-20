import 'package:fpdart/fpdart.dart';
import 'package:app_core/analytics_exception_handler/exception_handler.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';
import 'package:daily_tracker_feature/core/services/session_manager.dart';

import '../../../shared/params/create_user_params.dart';
import '../../repository/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository _authRepository;
  final SessionManager _sessionManager;

  RegisterUseCase(this._authRepository, this._sessionManager);

  Future<Either<bool, ErrorDetails>> call(CreateUserParams params) async {
    try {
      final res = await _authRepository.registerUser(params);
      _sessionManager.initialize(res);
      return const Left(true);
    } catch (e, s) {
      return Right(ExceptionHandler().handleException(e, s));
    }
  }
}
