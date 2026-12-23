import 'package:daily_tracker_feature/core/daily_tracker_wrapper_page.dart';
import 'package:daily_tracker_feature/features/authentication/login_page.dart';
import 'package:daily_tracker_feature/features/authentication/sign_up_form.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sample_latest/core/routing/routing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:daily_tracker_feature/data/repository/session_repository_impl.dart';

import '../features/dashboard/presentation/page/daily_tracker_dashboard.dart';
import '../features/profiles/presentation/profiles_page.dart';

class DailyTrackerRouterModule {
  static final _dailyTrackerShellNavigatorKey = GlobalKey<NavigatorState>();

  static get dailyTrackerShellNavigatorKey => _dailyTrackerShellNavigatorKey;

  static const _parentPath = 'tracker';
  static const _loginPage = '$_parentPath/login-page';
  static const _signUpPage = '$_parentPath/sign-up-page';
  static const _profilesPage = '$_parentPath/profiles-page';
  static const _dailyTrackerDashboardPage =
      '$_parentPath/daily-tracker-dashboard';

  static const logInPath = '${Routing.home}/$_loginPage';
  static const signUpPath = '${Routing.home}/$_signUpPage';
  static const profilesPath = '${Routing.home}/$_profilesPage';
  static const dailyTrackerDashboardPath =
      '${Routing.home}/$_dailyTrackerDashboardPage';

  /// TO handle the import when daily tracker package was not present.
  static const isStub = false;

  static ShellRoute dailyTrackerRoute() {
    return ShellRoute(
      navigatorKey: _dailyTrackerShellNavigatorKey,
      builder: (context, state, child) {
        return DailyTrackerWrapperPage(child: child);
      },
      routes: [
        GoRoute(
            path: _loginPage,
            name: 'login page',
            parentNavigatorKey: _dailyTrackerShellNavigatorKey,
            pageBuilder: (BuildContext context, GoRouterState state) {
              return const NoTransitionPage(child: LoginForm());
            },
            redirect: (context, state) async {
              final storage = SharedPreferencesAsync();
              if (await SessionRepositoryImpl(storage).loadSession() &&
                  (state.path?.contains(_loginPage) ?? false)) {
                if (await storage.containsKey('daily_tracker.selected_profile_id')) {
                  return dailyTrackerDashboardPath;
                }
                return profilesPath;
              }
              return null;
            }),
        GoRoute(
            path: _signUpPage,
            name: 'sign up page',
            parentNavigatorKey: _dailyTrackerShellNavigatorKey,
            pageBuilder: (BuildContext context, GoRouterState state) {
              return const NoTransitionPage(child: SignUpForm());
            }),
        GoRoute(
            path: _profilesPage,
            name: 'users page',
            parentNavigatorKey: _dailyTrackerShellNavigatorKey,
            pageBuilder: (BuildContext context, GoRouterState state) {
              return const NoTransitionPage(child: ProfilesView());
            }),
        GoRoute(
          path: _dailyTrackerDashboardPage,
          name: 'daily tracker',
          parentNavigatorKey: _dailyTrackerShellNavigatorKey,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return const NoTransitionPage(child: DailyTrackerHome());
          },
          // onExit: (context) async {
          // bool res = await CustomDialogs.buildAlertDialogWithYesOrNo(
          //   context,
          //   title: '!!! Alert !!!',
          //   content: 'Are you sure you want to exit?',
          // );
          // return res;
          // },
          routes: const [],
        ),
      ],
    );
  }
}
