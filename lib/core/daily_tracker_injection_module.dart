import 'package:daily_tracker_feature/core/cubit/initialization_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:app_core/core/data/base_service.dart';
import 'package:daily_tracker_feature/core/services/session_manager.dart';
import 'package:daily_tracker_feature/data/repository/auth_repository_impl.dart';
import 'package:daily_tracker_feature/data/repository/events_repos_impl.dart';
import 'package:daily_tracker_feature/data/repository/profiles_repo_impl.dart';
import 'package:daily_tracker_feature/domain/repository/auth_repository.dart';
import 'package:daily_tracker_feature/domain/repository/events_repository.dart';
import 'package:daily_tracker_feature/domain/usecases/auth/register_use_case.dart';
import 'package:daily_tracker_feature/domain/usecases/check_in/check_in_usecase.dart';
import 'package:daily_tracker_feature/domain/usecases/profile_events/create_update_event_usecase.dart';
import 'package:daily_tracker_feature/domain/usecases/profile_events/delete_event_usecase.dart';
import 'package:daily_tracker_feature/domain/usecases/profile_events/profile_existing_events_usecase.dart';
import 'package:daily_tracker_feature/domain/usecases/today_events/update_today_event_use_case.dart';
import 'package:daily_tracker_feature/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:daily_tracker_feature/features/authentication/presentation/cubit/sign_up_cubit.dart';
import 'package:daily_tracker_feature/shared/models/profiles_executed_task.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/repository/check_in_status_repo_impl.dart';
import '../domain/repository/check_in_status_repo.dart';
import '../domain/repository/profiles_repository.dart';
import '../domain/usecases/auth/auth_use_case.dart';
import '../domain/usecases/check_in/check_in_status_use_case.dart';
import '../domain/usecases/profile/create_edit_profile_usecase.dart';
import '../domain/usecases/profile/profiles_use_case.dart';
import '../domain/usecases/today_events/add_new_event_to_today_events_usecase.dart';
import '../domain/usecases/today_events/update_profile_existing_events_order_usecase.dart';
import '../features/dashboard/presentation/cubit/check_in_status_cubit.dart';
import '../features/profile_events/presentation/cubit/profile_events_cubit.dart';
import '../features/profiles/presentation/cubit/profiles_cubit.dart';
import '../features/today_events/presentation/cubit/today_events_cubit.dart';
import '../shared/models/profile_executed_task.dart';

class DailyTrackerInjectionModule {
  DailyTrackerInjectionModule._(); // Private constructor to enforce singleton

  static final DailyTrackerInjectionModule _instance =
      DailyTrackerInjectionModule._();

  factory DailyTrackerInjectionModule() => _instance;

  final GetIt injector = GetIt.instance;

  void registerDependencies() {
    _registerExecutedCacheManager();
    _registerApiDependencies();
    _registerRepositories();
    _registerUseCases();
    _registerBlocs();
  }

  void _registerApiDependencies() {
    injector.registerFactory<BaseService>(() => BaseService.instance);
  }

  void _registerRepositories() {
    injector
      ..registerFactory<ProfilesRepository>(
          () => ProfilesRepositoryImpl(injector(), injector()))
      ..registerFactory<AuthRepository>(() => AuthRepositoryImpl(injector()))
      ..registerFactory<EventsRepository>(
          () => EventRepositoryImpl(injector(), injector()))
      ..registerFactory<CheckInStatusRepository>(
          () => CheckInStatusRepositoryImpl(injector(), injector()));
  }

  void _registerUseCases() {
    injector
      ..registerFactory<AuthUseCase>(() => AuthUseCase(injector(), injector()))
      ..registerFactory<RegisterUseCase>(
          () => RegisterUseCase(injector(), injector()))
      ..registerFactory<ProfilesUseCase>(
          () => ProfilesUseCase(injector(), injector()))
      ..registerFactory<ProfileExistingEventsUseCase>(
          () => ProfileExistingEventsUseCase(injector(), injector()))
      ..registerFactory<PerformUserCheckInUseCase>(
          () => PerformUserCheckInUseCase(injector(), injector()))
      ..registerFactory<CheckInStatusUseCase>(
          () => CheckInStatusUseCase(injector(), injector()))
      ..registerFactory<CreateUpdateEventUseCase>(
          () => CreateUpdateEventUseCase(injector(), injector()))
      ..registerFactory<UpdateTodayEventUseCase>(
          () => UpdateTodayEventUseCase(injector(), injector()))
      ..registerFactory<CreateOrEditProfileUseCase>(
          () => CreateOrEditProfileUseCase(injector(), injector(), injector()))
      ..registerFactory<DeleteEventUseCase>(
          () => DeleteEventUseCase(injector(), injector()))
      ..registerFactory<UpdateProfileExistingEventsOrderUseCase>(() =>
          UpdateProfileExistingEventsOrderUseCase(
              injector(), injector<ProfileExecutedTask>()))
      ..registerFactory<AddNewEventToTodayEventUseCase>(
        () => AddNewEventToTodayEventUseCase(
            injector(), injector<ProfileExecutedTask>()),
      );
  }

  void _registerBlocs() {
    injector
      ..registerFactory<AuthCubit>(() => AuthCubit(injector(), injector()))
      ..registerFactory<SignUpCubit>(() => SignUpCubit(injector()))
      ..registerFactory<ProfilesCubit>(
          () => ProfilesCubit(injector(), injector()))
      ..registerFactory<CheckInStatusCubit>(
          () => CheckInStatusCubit(injector(), injector(), injector()))
      ..registerFactory<ProfileEventsCubit>(() => ProfileEventsCubit(
          injector<ProfileExistingEventsUseCase>(),
          injector<CreateUpdateEventUseCase>(),
          injector<DeleteEventUseCase>(),
          injector<UpdateProfileExistingEventsOrderUseCase>()))
      ..registerFactoryParam<TodayEventsCubit, CheckInStatusCubit, void>(
          (checkInStatusCubit, _) => TodayEventsCubit(
              injector<UpdateTodayEventUseCase>(),
              injector<AddNewEventToTodayEventUseCase>()))
      ..registerFactory<InitializationCubit>(
          () => InitializationCubit(injector(), injector()));
  }

  void _registerExecutedCacheManager() {
    if (!injector.isRegistered<SharedPreferencesAsync>()) {
      injector.registerLazySingleton<SharedPreferencesAsync>(
          () => SharedPreferencesAsync());
    }

    if (!injector.isRegistered<ProfileExecutedTask>()) {
      injector.registerSingleton<ProfileExecutedTask>(ProfileExecutedTask());
    }

    if (!injector.isRegistered<SessionManager>()) {
      injector.registerSingleton<SessionManager>(
          SessionManager(injector<SharedPreferencesAsync>()));
    }

    if (!injector.isRegistered<ProfilesExecutedTask>()) {
      injector.registerSingleton<ProfilesExecutedTask>(ProfilesExecutedTask());
    }
  }

  void unRegisterDependencies() {
    // Unregister Blocs
    injector
      ..unregister<AuthCubit>()
      ..unregister<SignUpCubit>()
      ..unregister<ProfilesCubit>()
      ..unregister<CheckInStatusCubit>()
      ..unregister<TodayEventsCubit>();

    // Unregister Use Cases
    injector
      ..unregister<AuthUseCase>()
      ..unregister<RegisterUseCase>()
      ..unregister<ProfilesUseCase>()
      ..unregister<ProfileExistingEventsUseCase>()
      ..unregister<PerformUserCheckInUseCase>()
      ..unregister<CheckInStatusUseCase>()
      ..unregister<CreateUpdateEventUseCase>()
      ..unregister<UpdateTodayEventUseCase>()
      ..unregister<CreateOrEditProfileUseCase>()
      ..unregister<DeleteEventUseCase>();

    // Unregister Repositories
    injector
      ..unregister<ProfilesRepository>()
      ..unregister<AuthRepository>()
      ..unregister<EventsRepository>()
      ..unregister<CheckInStatusRepository>();

    // Unregister Services
    injector.unregister<BaseService>();

    // Unregister Cache Managers or other Singletons
    if (injector.isRegistered<ProfileExecutedTask>()) {
      injector.unregister<ProfileExecutedTask>();
    }
    if (injector.isRegistered<SessionManager>()) {
      injector.unregister<SessionManager>();
    }
    if (injector.isRegistered<ProfilesExecutedTask>()) {
      injector.unregister<ProfilesExecutedTask>();
    }
    if (injector.isRegistered<SharedPreferencesAsync>()) {
      injector.unregister<SharedPreferencesAsync>();
    }
    if (injector.isRegistered<InitializationCubit>()) {
      injector.unregister<InitializationCubit>();
    }
  }
}
