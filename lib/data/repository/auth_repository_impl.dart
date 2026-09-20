import 'package:daily_tracker_feature/domain/entities/user_entity.dart';
import 'package:daily_tracker_feature/shared/params/create_user_params.dart';
import 'package:daily_tracker_feature/shared/params/user_credentails.dart';

import 'package:app_core/core/data/base_service.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';
import '../../domain/repository/auth_repository.dart';
import '../model/auth/create_user_response_dto.dart';
import '../model/auth/user_auth_dto.dart';

class AuthRepositoryImpl implements AuthRepository {
  final BaseService baseService;

  AuthRepositoryImpl(this.baseService);

  @override
  Future<UserAuthEntity> validateTheUserLoginCredentials(
      UserCredentialsParams params) async {
    UserAuthEntity? userEntity;

    final body = {
      'email': params.userEmail,
      'password': params.password,
    };

    final response = await baseService.makeRequest(
        url: 'auth/login',
        body: body,
        method: RequestType.post);
    if (response != null) {
      userEntity = UserAuthDTO.fromJson(response).toEntity();
    } else {
      throw UnimplementedError();
    }
    return userEntity;
  }

  @override
  Future<UserAuthEntity> registerUser(CreateUserParams params) async {
    final body = {
      'name': params.name,
      'email': params.email,
      'password': params.password,
    };

    final response = await baseService.makeRequest(
        url: 'auth/register',
        body: body,
        method: RequestType.post);

    if (response != null) {
      return CreateUserResponseDTO.fromJson(response).toEntity();
    } else {
      throw UnimplementedError();
    }
  }
}
