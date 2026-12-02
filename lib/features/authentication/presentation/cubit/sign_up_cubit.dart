import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:app_core/core/mixins/notifiers.dart';
import 'package:daily_tracker_feature/domain/usecases/auth/register_use_case.dart';
import 'package:daily_tracker_feature/shared/params/create_user_params.dart';

part 'sign_up_state.dart';

class SignUpCubit extends Cubit<SignUpState> {
  final RegisterUseCase _registerUseCase;

  SignUpCubit(this._registerUseCase) : super(const SignUpInitial());

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    emit(const SignUpLoading());

    final params = CreateUserParams(
      name: name,
      email: email,
      password: password,
    );

    final result = await _registerUseCase.call(params);

    return result.fold(
      (success) {
        emit(const SignUpSuccess());
                Notifiers.toastNotifier('Successfully created!!!');
        return true;
      },
      (error) {
        final message = error.message ?? 'Registration failed';
        emit(SignUpFailure(message));
        Notifiers.toastNotifier(message);
        return false;
      },
    );
  }
}
