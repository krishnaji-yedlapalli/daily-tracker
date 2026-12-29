import 'package:app_core/analytics_exception_handler/error_presenter.dart';
import 'package:app_core/core/routing/routing_exports.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:app_core/core/mixins/notifiers.dart';
import 'package:daily_tracker_feature/domain/usecases/auth/register_use_case.dart';
import 'package:daily_tracker_feature/shared/params/create_user_params.dart';

import '../../../../core/analytics/daily_tracker_analytics.dart';

part 'sign_up_state.dart';

class SignUpCubit extends Cubit<SignUpState> {
  final RegisterUseCase _registerUseCase;
  final DailyTrackerAnalytics _analytics;

  SignUpCubit(this._registerUseCase, this._analytics)
      : super(const SignUpInitial());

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
      (failure) {
        final context = NavigationKeys.navigatorKey.currentContext;
        if (context != null) ErrorPresenter.presentToast(failure, context);
        emit(SignUpFailure(failure.messageKey));
        return false;
      },
      (success) {
        emit(const SignUpSuccess());
        Notifiers.toastNotifier('Successfully created!!!');
        _analytics.logSignUp();
        return success;
      },
    );
  }
}
