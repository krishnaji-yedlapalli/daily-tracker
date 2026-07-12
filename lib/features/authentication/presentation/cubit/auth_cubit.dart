import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sample_latest/core/mixins/notifiers.dart';
import '../../../../domain/usecases/auth/auth_use_case.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthUseCase _authUseCase;
  final SharedPreferencesAsync asyncPrefs;

  static const String userEmailKey = 'user_email';

  AuthCubit(this._authUseCase, this.asyncPrefs) : super(AuthStateLoading());

  Future<bool> validateUserCredentials(String email, String pwd) async {
    var status = false;
    final completer = Completer();

    final res = await _authUseCase.call(email, pwd);
    res.fold((loginStatus) async {
      if (loginStatus) {
        await asyncPrefs.setString(userEmailKey, email);
      }
      status = loginStatus;
      completer.complete();
    }, (error) {
      Notifiers.toastNotifier('Invalid Credentials');
    });
    await completer.future;
    return status;
  }
}
