import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/data/network/app_failure_mapper.dart';
import 'package:app_core/core/data/network/network_response.dart';
import 'package:fpdart/fpdart.dart';

Either<AppFailure, R> mapTrackerResult<T, R>(
  Either<AppFailure, NetworkResponse<T>> result,
  R Function(NetworkResponse<T>) decode,
) =>
    result.match(
      Left.new,
      (response) {
        try {
          return Right(decode(response));
        } catch (error) {
          return Left(appFailureFrom(error));
        }
      },
    );
