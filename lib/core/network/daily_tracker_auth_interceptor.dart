import 'package:daily_tracker_feature/domain/repository/session_repository.dart';
import 'package:dio/dio.dart';

/// Attaches the daily-tracker session JWT as a Bearer token.
///
/// Skips attachment when `skipAuth: true` is set in request extras
/// (e.g. login / register), or when no session token is available.
class DailyTrackerAuthInterceptor extends Interceptor {
  DailyTrackerAuthInterceptor(this._sessionRepository);

  final SessionRepository _sessionRepository;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    if (options.extra['skipAuth'] == true) {
      return handler.next(options);
    }

    final token = _sessionRepository.token;
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }
}
