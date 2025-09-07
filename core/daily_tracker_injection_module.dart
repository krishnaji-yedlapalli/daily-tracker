import 'package:sample_latest/features/daily_tracker/core/cubit/initialization_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:sample_latest/core/data/base_service.dart';
import 'package:sample_latest/features/daily_tracker/core/services/session_manager.dart';
import 'package:sample_latest/features/daily_tracker/data/repository/auth_repository_impl.dart';
import 'package:sample_latest/features/daily_tracker/data/repository/events_repos_impl.dart';
import 'package:sample_latest/features/daily_tracker/data/repository/profiles_repo_impl.dart';
import 'package:sample_latest/features/daily_tracker/domain/repository/authRepository.dart';
import 'package:sample_latest/features/daily_tracker/domain/repository/events_repository.dart';
import 'package:sample_latest/features/daily_tracker/domain/usecases/auth_use_case.dart';
import 'package:sample_latest/features/daily_tracker/domain/usecases/check_in_usecase.dart';
import 'package:sample_latest/features/daily_tracker/domain/usecases/create_edit_profile_usecase.dart';
import 'package:sample_latest/features/daily_tracker/domain/usecases/create_update_event_usecase.dart';
import 'package:sample_latest/features/daily_tracker/domain/usecases/delete_event_usecase.dart';
import 'package:sample_latest/features/daily_tracker/domain/usecases/events_usecase.dart';
import 'package:sample_latest/features/daily_tracker/domain/usecases/update_today_event_useCase.dart';
import 'package:sample_latest/features/daily_tracker/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:sample_latest/features/daily_tracker/shared/models/profiles_executed_task.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/repository/checkIn_status_repo_impl.dart';
import '../domain/repository/authRepository.dart';
import '../domain/repository/check_in_status_repo.dart';
import '../domain/repository/profiles_repository.dart';
import '../domain/usecases/add_new_event_to_today_events_usecase.dart';
import '../domain/usecases/check_in_status_useCase.dart';
import '../domain/usecases/update_events_order_usecase.dart';
import '../domain/usecases/users_useCase.dart';
import '../features/events/presentation/cubit/today_events_cubit.dart';
import '../features/events/presentation/cubit/existing_events_cubit.dart';
import '../features/greetings/presentation/cubit/check_in_status_cubit.dart';
import '../features/users/presentation/cubit/profiles_cubit.dart';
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
      ..registerFactory<ProfilesUseCase>(
          () => ProfilesUseCase(injector(), injector()))
      ..registerFactory<ExistingEventsUseCase>(
          () => ExistingEventsUseCase(injector(), injector()))
      ..registerFactory<PerformUserCheckInUseCase>(
          () => PerformUserCheckInUseCase(injector(), injector()))
      ..registerFactory<CheckInStatusUseCase>(
          () => CheckInStatusUseCase(injector(), injector()))
      ..registerFactory<CreateUpdateEventUseCase>(
          () => CreateUpdateEventUseCase(injector(), injector()))
      ..registerFactory<UpdateTodayEventUseCase>(
          () => UpdateTodayEventUseCase(injector(), injector()))
      ..registerFactory<CreateOrEditProfileUseCase>(
          () => CreateOrEditProfileUseCase(injector(), injector()))
      ..registerFactory<DeleteEventUseCase>(
          () => DeleteEventUseCase(injector(), injector()))
          ..registerFactory<UpdateExitingEventsOrderUseCase>(
          () => UpdateExitingEventsOrderUseCase(injector(), injector<ProfileExecutedTask>()))
            ..registerFactory<AddNewEventToTodayEventUseCase>(
                  () => AddNewEventToTodayEventUseCase(injector(), injector<ProfileExecutedTask>()),
      );
  }

  void _registerBlocs() {
    injector
      ..registerFactory<AuthCubit>(() => AuthCubit(injector(), injector()))
      ..registerFactory<ProfilesCubit>(
          () => ProfilesCubit(injector(), injector()))
      ..registerFactory<CheckInStatusCubit>(
          () => CheckInStatusCubit(injector(), injector(), injector()))
      ..registerFactory<ExistingEventsCubit>(
              () => ExistingEventsCubit(injector<ExistingEventsUseCase>(), injector<CreateUpdateEventUseCase>(), injector<DeleteEventUseCase>(), injector<UpdateExitingEventsOrderUseCase>()))
      ..registerFactoryParam<TodayEventsCubit, CheckInStatusCubit, void>(
          (checkInStatusCubit, _) => TodayEventsCubit(
              injector<UpdateExitingEventsOrderUseCase>(), injector<UpdateTodayEventUseCase>(), injector<AddNewEventToTodayEventUseCase>()))
      ..registerFactory<InitializationCubit>(
          () => InitializationCubit(injector(), injector()));
  }

  void _registerExecutedCacheManager() {

    if (!injector.isRegistered<SharedPreferencesAsync>()) {
      injector.registerLazySingleton<SharedPreferencesAsync>(() => SharedPreferencesAsync());
    }

    if (!injector.isRegistered<ProfileExecutedTask>()) {
      injector.registerSingleton<ProfileExecutedTask>(ProfileExecutedTask());
    }

    if (!injector.isRegistered<SessionManager>()) {
      injector.registerSingleton<SessionManager>(SessionManager(injector<SharedPreferencesAsync>()));
    }

    if (!injector.isRegistered<ProfilesExecutedTask>()) {
      injector.registerSingleton<ProfilesExecutedTask>(ProfilesExecutedTask());
    }
  }

  void unRegisterDependencies() {
    // Unregister Blocs
    injector
      ..unregister<AuthCubit>()
      ..unregister<ProfilesCubit>()
      ..unregister<CheckInStatusCubit>()
      ..unregister<TodayEventsCubit>();

    // Unregister Use Cases
    injector
      ..unregister<AuthUseCase>()
      ..unregister<ProfilesUseCase>()
      ..unregister<ExistingEventsUseCase>()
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
