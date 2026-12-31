import 'package:app_core/core/data/network/network_client.dart';
import 'package:app_core/core/data/network/network_injection_module.dart';
import 'package:app_core/core/firebase/services/firebase_analytics_service.dart';
import 'package:app_core/core/services/cut_off_announcement_service.dart';
import 'package:daily_tracker_feature/core/analytics/daily_tracker_analytics.dart';
import 'package:daily_tracker_feature/core/cubit/initialization_cubit.dart';
import 'package:daily_tracker_feature/core/daily_tracker_router_module.dart';
import 'package:sample_latest/core/routing/routing.dart';
import 'package:daily_tracker_feature/core/network/daily_tracker_network_cancellation.dart';
import 'package:daily_tracker_feature/core/network/daily_tracker_network_module.dart';
import 'package:daily_tracker_feature/data/cache/profile_cache_impl.dart';
import 'package:daily_tracker_feature/data/cache/profiles_cache_impl.dart';
import 'package:daily_tracker_feature/data/repository/auth_repository_impl.dart';
import 'package:daily_tracker_feature/data/repository/check_in_status_repo_impl.dart';
import 'package:daily_tracker_feature/data/repository/events_repos_impl.dart';
import 'package:daily_tracker_feature/data/repository/profiles_repo_impl.dart';
import 'package:daily_tracker_feature/data/repository/session_repository_impl.dart';
import 'package:daily_tracker_feature/domain/repository/auth_repository.dart';
import 'package:daily_tracker_feature/domain/repository/check_in_status_repo.dart';
import 'package:daily_tracker_feature/domain/repository/events_repository.dart';
import 'package:daily_tracker_feature/domain/repository/profile_cache.dart';
import 'package:daily_tracker_feature/domain/repository/profiles_cache.dart';
import 'package:daily_tracker_feature/domain/repository/profiles_repository.dart';
import 'package:daily_tracker_feature/domain/repository/session_repository.dart';
import 'package:daily_tracker_feature/domain/usecases/auth/auth_use_case.dart';
import 'package:daily_tracker_feature/domain/usecases/auth/register_use_case.dart';
import 'package:daily_tracker_feature/domain/usecases/check_in/check_in_status_use_case.dart';
import 'package:daily_tracker_feature/domain/usecases/check_in/check_in_usecase.dart';
import 'package:daily_tracker_feature/domain/usecases/profile/create_edit_profile_usecase.dart';
import 'package:daily_tracker_feature/domain/usecases/profile/profiles_use_case.dart';
import 'package:daily_tracker_feature/domain/usecases/profile/select_profile_usecase.dart';
import 'package:daily_tracker_feature/domain/usecases/profile_events/create_update_event_usecase.dart';
import 'package:daily_tracker_feature/domain/usecases/profile_events/delete_event_usecase.dart';
import 'package:daily_tracker_feature/domain/usecases/profile_events/profile_existing_events_usecase.dart';
import 'package:daily_tracker_feature/domain/usecases/today_events/add_new_event_to_today_events_usecase.dart';
import 'package:daily_tracker_feature/domain/usecases/today_events/update_profile_existing_events_order_usecase.dart';
import 'package:daily_tracker_feature/domain/usecases/today_events/update_today_event_use_case.dart';
import 'package:daily_tracker_feature/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:daily_tracker_feature/features/authentication/presentation/cubit/sign_up_cubit.dart';
import 'package:daily_tracker_feature/features/dashboard/presentation/cubit/check_in_status_cubit.dart';
import 'package:daily_tracker_feature/features/profile_events/presentation/cubit/profile_events_cubit.dart';
import 'package:daily_tracker_feature/features/profiles/presentation/cubit/profiles_cubit.dart';
import 'package:daily_tracker_feature/features/today_events/presentation/cubit/today_events_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DailyTrackerInjectionModule {
  DailyTrackerInjectionModule._();

  static final DailyTrackerInjectionModule _instance =
      DailyTrackerInjectionModule._();

  factory DailyTrackerInjectionModule() => _instance;

  final GetIt injector = GetIt.instance;

  void registerDependencies() {
    _registerServices();
    _registerCacheAndSession();
    _registerApiDependencies();
    _registerRepositories();
    _registerUseCases();
    _registerBlocs();
  }

  void _registerServices() {
    if (!injector.isRegistered<CutOffAnnouncementService>()) {
      injector.registerLazySingleton<CutOffAnnouncementService>(
          () => CutOffAnnouncementService());
    }
    if (!injector.isRegistered<DailyTrackerAnalytics>()) {
      injector.registerLazySingleton<DailyTrackerAnalytics>(() =>
          DailyTrackerAnalytics(GetIt.instance<FirebaseAnalyticsService>(),
              injector<SessionRepository>(), injector<ProfileCache>()));
    }
  }

  void _registerCacheAndSession() {
    if (!injector.isRegistered<SharedPreferencesAsync>()) {
      injector.registerLazySingleton<SharedPreferencesAsync>(
          () => SharedPreferencesAsync());
    }

    if (!injector.isRegistered<SessionRepository>()) {
      injector.registerSingleton<SessionRepository>(
          SessionRepositoryImpl(injector<SharedPreferencesAsync>()));
    }

    if (!injector.isRegistered<ProfileCache>()) {
      injector.registerSingleton<ProfileCache>(ProfileCacheImpl());
    }

    if (!injector.isRegistered<ProfilesCache>()) {
      injector.registerSingleton<ProfilesCache>(ProfilesCacheImpl());
    }
  }

  void _registerApiDependencies() {
    if (!injector.isRegistered<NetworkClient>(
        instanceName: NetworkClientName.dailyTracker)) {
      injector.registerLazySingleton<NetworkClient>(
        () => DailyTrackerNetworkModule.build(
          sessionRepository: injector<SessionRepository>(),
          onSessionExpired: () {
            injector<ProfileCache>().reset();
            injector<ProfilesCache>().setProfiles([]);
            Routing.router.go(DailyTrackerRouterModule.logInPath);
            DailyTrackerNetworkCancellation.cancelAllRequests();
          },
        ),
        instanceName: NetworkClientName.dailyTracker,
      );
    }
  }

  void _registerRepositories() {
    final client =
        injector<NetworkClient>(instanceName: NetworkClientName.dailyTracker);

    if (!injector.isRegistered<AuthRepository>()) {
      injector
          .registerFactory<AuthRepository>(() => AuthRepositoryImpl(client));
    }
    if (!injector.isRegistered<ProfilesRepository>()) {
      injector.registerFactory<ProfilesRepository>(
          () => ProfilesRepositoryImpl(client, injector()));
    }
    if (!injector.isRegistered<EventsRepository>()) {
      injector.registerFactory<EventsRepository>(
          () => EventRepositoryImpl(client, injector()));
    }
    if (!injector.isRegistered<CheckInStatusRepository>()) {
      injector.registerFactory<CheckInStatusRepository>(
          () => CheckInStatusRepositoryImpl(client, injector()));
    }
  }

  void _registerUseCases() {
    if (!injector.isRegistered<AuthUseCase>()) {
      injector.registerFactory<AuthUseCase>(
          () => AuthUseCase(injector(), injector()));
    }
    if (!injector.isRegistered<RegisterUseCase>()) {
      injector
          .registerFactory<RegisterUseCase>(() => RegisterUseCase(injector()));
    }
    if (!injector.isRegistered<ProfilesUseCase>()) {
      injector.registerFactory<ProfilesUseCase>(
          () => ProfilesUseCase(injector(), injector<ProfilesCache>()));
    }
    if (!injector.isRegistered<SelectProfileUseCase>()) {
      injector.registerFactory<SelectProfileUseCase>(() => SelectProfileUseCase(
          injector(), injector<ProfileCache>(), injector<DailyTrackerAnalytics>()));
    }
    if (!injector.isRegistered<CreateOrEditProfileUseCase>()) {
      injector.registerFactory<CreateOrEditProfileUseCase>(() =>
          CreateOrEditProfileUseCase(injector(), injector<ProfilesCache>(),
              injector(), injector<DailyTrackerAnalytics>()));
    }
    if (!injector.isRegistered<ProfileExistingEventsUseCase>()) {
      injector.registerFactory<ProfileExistingEventsUseCase>(() =>
          ProfileExistingEventsUseCase(injector(), injector<ProfileCache>()));
    }
    if (!injector.isRegistered<PerformUserCheckInUseCase>()) {
      injector.registerFactory<PerformUserCheckInUseCase>(() =>
          PerformUserCheckInUseCase(injector(), injector<ProfileCache>()));
    }
    if (!injector.isRegistered<CheckInStatusUseCase>()) {
      injector.registerFactory<CheckInStatusUseCase>(
          () => CheckInStatusUseCase(injector(), injector<ProfileCache>()));
    }
    if (!injector.isRegistered<CreateUpdateEventUseCase>()) {
      injector.registerFactory<CreateUpdateEventUseCase>(() =>
          CreateUpdateEventUseCase(
              injector(), injector(), injector<DailyTrackerAnalytics>()));
    }
    if (!injector.isRegistered<UpdateTodayEventUseCase>()) {
      injector.registerFactory<UpdateTodayEventUseCase>(
          () => UpdateTodayEventUseCase(injector(), injector<ProfileCache>()));
    }
    if (!injector.isRegistered<DeleteEventUseCase>()) {
      injector.registerFactory<DeleteEventUseCase>(() => DeleteEventUseCase(
          injector(), injector(), injector<DailyTrackerAnalytics>()));
    }
    if (!injector.isRegistered<UpdateProfileExistingEventsOrderUseCase>()) {
      injector.registerFactory<UpdateProfileExistingEventsOrderUseCase>(() =>
          UpdateProfileExistingEventsOrderUseCase(
              injector(), injector<ProfileCache>()));
    }
    if (!injector.isRegistered<AddNewEventToTodayEventUseCase>()) {
      injector.registerFactory<AddNewEventToTodayEventUseCase>(
          () => AddNewEventToTodayEventUseCase(injector<ProfileCache>()));
    }
  }

  void _registerBlocs() {
    if (!injector.isRegistered<AuthCubit>()) {
      injector.registerFactory<AuthCubit>(() => AuthCubit(
          injector(), injector(), injector<DailyTrackerAnalytics>()));
    }
    if (!injector.isRegistered<SignUpCubit>()) {
      injector.registerFactory<SignUpCubit>(
          () => SignUpCubit(injector(), injector<DailyTrackerAnalytics>()));
    }
    if (!injector.isRegistered<ProfilesCubit>()) {
      injector.registerFactory<ProfilesCubit>(
          () => ProfilesCubit(injector(), injector(), injector()));
    }
    if (!injector.isRegistered<CheckInStatusCubit>()) {
      injector.registerFactory<CheckInStatusCubit>(() => CheckInStatusCubit(
          injector(),
          injector(),
          injector(),
          injector<ProfileCache>(),
          injector<DailyTrackerAnalytics>()));
    }
    if (!injector.isRegistered<ProfileEventsCubit>()) {
      injector.registerFactory<ProfileEventsCubit>(() => ProfileEventsCubit(
          injector<ProfileExistingEventsUseCase>(),
          injector<CreateUpdateEventUseCase>(),
          injector<DeleteEventUseCase>(),
          injector<UpdateProfileExistingEventsOrderUseCase>()));
    }
    if (!injector.isRegistered<TodayEventsCubit>()) {
      injector.registerFactoryParam<TodayEventsCubit, CheckInStatusCubit, void>(
          (checkInStatusCubit, _) => TodayEventsCubit(
              injector<UpdateTodayEventUseCase>(),
              injector<AddNewEventToTodayEventUseCase>(),
              injector<CutOffAnnouncementService>(),
              injector<ProfileCache>(),
              injector<DailyTrackerAnalytics>()));
    }
    if (!injector.isRegistered<InitializationCubit>()) {
      injector.registerFactory<InitializationCubit>(
          () => InitializationCubit(injector(), injector<ProfileCache>()));
    }
  }

  void unRegisterDependencies() {
    // Blocs
    injector
      ..unregister<AuthCubit>()
      ..unregister<SignUpCubit>()
      ..unregister<ProfilesCubit>()
      ..unregister<CheckInStatusCubit>()
      ..unregister<TodayEventsCubit>();

    // Use Cases
    injector
      ..unregister<AuthUseCase>()
      ..unregister<RegisterUseCase>()
      ..unregister<ProfilesUseCase>()
      ..unregister<SelectProfileUseCase>()
      ..unregister<ProfileExistingEventsUseCase>()
      ..unregister<PerformUserCheckInUseCase>()
      ..unregister<CheckInStatusUseCase>()
      ..unregister<CreateUpdateEventUseCase>()
      ..unregister<UpdateTodayEventUseCase>()
      ..unregister<CreateOrEditProfileUseCase>()
      ..unregister<DeleteEventUseCase>()
      ..unregister<UpdateProfileExistingEventsOrderUseCase>()
      ..unregister<AddNewEventToTodayEventUseCase>();

    // Repositories
    injector
      ..unregister<AuthRepository>()
      ..unregister<ProfilesRepository>()
      ..unregister<EventsRepository>()
      ..unregister<CheckInStatusRepository>();

    // Network client
    if (injector.isRegistered<NetworkClient>(
        instanceName: NetworkClientName.dailyTracker)) {
      injector.unregister<NetworkClient>(
          instanceName: NetworkClientName.dailyTracker);
    }

    // Singletons
    if (injector.isRegistered<ProfileCache>()) {
      injector.unregister<ProfileCache>();
    }
    if (injector.isRegistered<ProfilesCache>()) {
      injector.unregister<ProfilesCache>();
    }
    if (injector.isRegistered<SessionRepository>()) {
      injector.unregister<SessionRepository>();
    }
    if (injector.isRegistered<SharedPreferencesAsync>()) {
      injector.unregister<SharedPreferencesAsync>();
    }
    if (injector.isRegistered<CutOffAnnouncementService>()) {
      injector.unregister<CutOffAnnouncementService>();
    }
    if (injector.isRegistered<DailyTrackerAnalytics>()) {
      injector.unregister<DailyTrackerAnalytics>();
    }
    if (injector.isRegistered<InitializationCubit>()) {
      injector.unregister<InitializationCubit>();
    }
  }
}
