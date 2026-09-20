import 'package:feature_discovery/feature_discovery.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:ui_kit/mixins/loaders.dart';
import 'package:daily_tracker_feature/core/cubit/initialization_cubit.dart';
import 'package:daily_tracker_feature/core/daily_tracker_injection_module.dart';

import '../features/authentication/presentation/cubit/auth_cubit.dart';
import '../features/authentication/presentation/cubit/sign_up_cubit.dart';
import '../features/dashboard/presentation/cubit/check_in_status_cubit.dart';
import '../features/profiles/presentation/cubit/profiles_cubit.dart';
import '../features/today_events/presentation/cubit/today_events_cubit.dart';

class DailyTrackerWrapperPage extends StatefulWidget {
  const DailyTrackerWrapperPage({super.key, required this.child});

  final Widget child;

  @override
  State<DailyTrackerWrapperPage> createState() =>
      _DailyTrackerWrapperPageState();
}

class _DailyTrackerWrapperPageState extends State<DailyTrackerWrapperPage>
    with Loaders {
  @override
  void initState() {
    DailyTrackerInjectionModule().registerDependencies();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (status, result) {
        if (status) {
          DailyTrackerInjectionModule().unRegisterDependencies();
        }
      },
      child: BlocProvider<InitializationCubit>(
        create: (context) => GetIt.instance<InitializationCubit>()..load(),
        child: BlocBuilder<InitializationCubit, InitializationState>(
          builder: (context, state) {
            if (state is Initialized) {
              final injector = GetIt.instance;
              return FeatureDiscovery.withProvider(
                persistenceProvider: const NoPersistenceProvider(),
                child: MultiBlocProvider(
                  providers: [
                    BlocProvider(
                        create: (BuildContext context) =>
                            injector<ProfilesCubit>()),
                    BlocProvider(
                        create: (BuildContext context) =>
                            injector<CheckInStatusCubit>()),
                    BlocProvider(
                        create: (BuildContext context) =>
                            injector<AuthCubit>()),
                    BlocProvider(
                        create: (BuildContext context) =>
                            injector<SignUpCubit>()),
                    BlocProvider(
                        create: (BuildContext context) =>
                            injector<TodayEventsCubit>(
                                param1: context.read<CheckInStatusCubit>())),
                  ],
                  child: widget.child,
                ),
              );
            }
            return circularLoader();
          },
        ),
      ),
    );
  }
}
