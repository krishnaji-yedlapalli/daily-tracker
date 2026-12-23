import 'package:app_core/core/data/network/app_failure.dart';
import 'package:fpdart/fpdart.dart';

extension RequireTrackerResult<T> on Either<AppFailure, T> {
  T requireValue() => match((failure) => throw failure, (value) => value);
}
