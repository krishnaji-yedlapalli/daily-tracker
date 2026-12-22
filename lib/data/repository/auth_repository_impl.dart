import 'package:app_core/core/data/network/app_failure.dart';
import 'package:fpdart/fpdart.dart';
import 'map_tracker_result.dart';
import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/utils/service_enums_typedef.dart';
import 'package:daily_tracker_feature/core/network/daily_tracker_network_constants.dart';
import 'package:daily_tracker_feature/domain/entities/user_entity.dart';
import 'package:daily_tracker_feature/shared/params/create_user_params.dart';
import 'package:daily_tracker_feature/shared/params/user_credentails.dart';

import '../../domain/repository/auth_repository.dart';
import '../model/auth/user_auth_dto.dart';

class AuthRepositoryImpl implements AuthRepository {
  final NetworkClient _networkClient;

  AuthRepositoryImpl(this._networkClient);

  @override
  Future<Either<AppFailure, UserAuthEntity>> validateTheUserLoginCredentials(
      UserCredentialsParams params) async {
    final result = await _networkClient.makeRequest<UserAuthEntity>(
      url: DailyTrackerNetworkConstants.login,
      method: RequestType.post,
      body: {
        'email': params.userEmail,
        'password': params.password,
      },
      decoder: (json) => UserAuthDTO.fromJson(json).toEntity(),
      extras: const {'skipAuth': true},
    );

    return mapTrackerResult(result,
      (response) => response.data,
    );
  }

  @override
  Future<Either<AppFailure, UserAuthEntity>> registerUser(CreateUserParams params) async {
    final result = await _networkClient.makeRequest<UserAuthEntity>(
      url: DailyTrackerNetworkConstants.register,
      method: RequestType.post,
      body: {
        'name': params.name,
        'email': params.email,
        'password': params.password,
      },
      decoder: (json) => UserAuthDTO.fromJson(json).toEntity(),
      extras: const {'skipAuth': true},
    );

    return mapTrackerResult(result,
      (response) => response.data,
    );
  }
}
