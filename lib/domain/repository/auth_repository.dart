import 'package:app_core/core/data/network/app_failure.dart';
import 'package:fpdart/fpdart.dart';
import '../../shared/params/create_user_params.dart';
import '../../shared/params/user_credentails.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<AppFailure, UserAuthEntity>> validateTheUserLoginCredentials(
      UserCredentialsParams params);

  Future<Either<AppFailure, UserAuthEntity>> registerUser(CreateUserParams params);
}
