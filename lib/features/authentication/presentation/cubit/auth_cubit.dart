import 'package:app_core/analytics_exception_handler/error_presenter.dart';
import 'package:app_core/core/routing/routing_exports.dart';
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/analytics/daily_tracker_analytics.dart';
import '../../../../domain/usecases/auth/auth_use_case.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthUseCase _authUseCase;
  final SharedPreferencesAsync asyncPrefs;
  final DailyTrackerAnalytics _analytics;

  static const String userEmailKey = 'user_email';

  AuthCubit(this._authUseCase, this.asyncPrefs, this._analytics)
      : super(AuthStateLoading());

  Future<bool> validateUserCredentials(String email, String pwd) async {
    var status = false;
    final completer = Completer();

    final res = await _authUseCase.call(email, pwd);
    res.fold((failure) {
      final context = NavigationKeys.navigatorKey.currentContext;
      if (context != null) ErrorPresenter.presentToast(failure, context);
      completer.complete();
    }, (loginStatus) async {
      if (loginStatus) {
        await asyncPrefs.setString(userEmailKey, email);
        _analytics.logLogin();
      }
      status = loginStatus;
      completer.complete();
    });
    await completer.future;
    return status;
  }
}
