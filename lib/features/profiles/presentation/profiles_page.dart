import 'package:ui_kit/exception.dart';
import 'package:daily_tracker_feature/core/network/daily_tracker_network_cancellation.dart';
import 'package:daily_tracker_feature/domain/repository/session_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:app_core/core/device/enums/device_enums.dart';
import 'package:ui_kit/widgets/responsive_widgets/widgets.dart';
import 'package:ui_kit/mixins/loaders.dart';
import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';

import 'package:ui_kit/mixins/dialogs.dart';
import '../../../core/daily_tracker_router_module.dart';
import 'create_profile_dialog.dart';
import 'cubit/profiles_cubit.dart';

class ProfilesView extends StatefulWidget {
  const ProfilesView({super.key});

  @override
  State<ProfilesView> createState() => _ProfilesViewState();
}

class _ProfilesViewState extends State<ProfilesView>
    with Loaders, CustomDialogs {
  @override
  void initState() {
    super.initState();
    // Load profiles once when the widget is first initialized.
    context.read<ProfilesCubit>().loadExistingProfiles();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
              onPressed: () async {
                await GetIt.instance<SessionRepository>().clearSession();
                if (mounted) {
                  context.go(DailyTrackerRouterModule.logInPath);
                }
                DailyTrackerNetworkCancellation.cancelAllRequests();
              },
              icon: const Icon(Icons.login_outlined))
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _onCreateOfProfile(context),
          label: const Text('Create Profile'),
          icon: const Icon(Icons.add)),
      body: AdaptivePadding(
        child: BlocBuilder<ProfilesCubit, ProfilesState>(
            builder: (context, ProfilesState profilesState) {
          if (profilesState is ProfilesStateLoaded) {
            return _LoadedView(
                profiles: profilesState.profiles,
                selectedProfile: profilesState.selectedProfile);
          } else if (profilesState is ProfilesStateFailed) {
            return ExceptionView(profilesState.failure,
              onRetry: () => context.read<ProfilesCubit>().loadExistingProfiles());
          } else {
            return circularLoader();
          }
        }),
      ),
    );
  }

  void _onCreateOfProfile(BuildContext context) {
    adaptiveDialog(context, CreateOrEditProfile(context));
  }
}

/// The main view displayed when profiles are loaded.
class _LoadedView extends StatelessWidget {
  final List<ProfileEntity> profiles;
  final ProfileEntity? selectedProfile;

  const _LoadedView({required this.profiles, this.selectedProfile});

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfilesCubit, ProfilesState>(
      listener: (context, state) {
        if (state is ProfileSelectionConfirmed) {
          GoRouter.of(context)
              .go(DailyTrackerRouterModule.dailyTrackerDashboardPath);
        }
      },
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
            image: DecorationImage(
                image: AssetImage(
                  'packages/daily_tracker_feature/assets/auth/user_landscape_image.png',
                ),
                opacity: 0.1,
                fit: BoxFit.cover)),
        child: AdaptiveContainer(
          child: profiles.isEmpty
              ? _EmptyProfileView()
              : _ProfilesView(
                  profiles: profiles, selectedProfile: selectedProfile),
        ),
      ),
    );
  }
}

/// A dedicated widget for displaying the list of profiles and the details of the selected one.
class _ProfilesView extends StatelessWidget {
  final List<ProfileEntity> profiles;
  final ProfileEntity? selectedProfile;

  const _ProfilesView({required this.profiles, this.selectedProfile});

  @override
  Widget build(BuildContext context) {
    return AdaptiveLayoutBuilder(builder: (context, deviceResolutionType) {
      final isMobile =
          deviceResolutionType == DeviceResolutionType.mobilePortrait;

      if (isMobile) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _ProfileListView(profiles: profiles),
              if (selectedProfile != null) ...[
                const SizedBox(height: 16),
                _ProfileDetailsView(profile: selectedProfile!),
              ]
            ],
          ),
        );
      }

      return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.max,
          children: [
            Expanded(
              flex: 1,
              child: _ProfileListView(profiles: profiles),
            ),
            if (selectedProfile != null)
              Expanded(
                flex: 2,
                child: _ProfileDetailsView(profile: selectedProfile!),
              )
          ]);
    });
  }
}

/// Widget to display the list of user profiles.
class _ProfileListView extends StatelessWidget {
  const _ProfileListView({
    required this.profiles,
  });

  final List<ProfileEntity> profiles;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          'Profiles',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        ListView.separated(
            itemCount: profiles.length,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemBuilder: (context, index) {
              final profile = profiles.elementAt(index);
              return ListTile(
                leading: const Icon(Icons.school),
                title: Text(profile.name),
                selected: profile.isSelected,
                selectedTileColor: Colors.green,
                onTap: () => context
                    .read<ProfilesCubit>()
                    .onSelectionOfProfile(profile.id),
              );
            },
            separatorBuilder: (BuildContext context, int index) =>
                const Divider())
      ],
    );
  }
}

/// Widget to display the details of the selected profile.
class _ProfileDetailsView extends StatelessWidget {
  final ProfileEntity profile;

  const _ProfileDetailsView({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Card(
        child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Text : ${profile.name}'),
          Container(
            alignment: Alignment.center,
            width: 200,
            child: ElevatedButton(
                onPressed: () =>
                    context.read<ProfilesCubit>().confirmProfileSelection(),
                child: const Text('GO')),
          )
        ],
      ),
    ));
  }
}

/// Widget displayed when there are no profiles created yet.
class _EmptyProfileView extends StatelessWidget with CustomDialogs {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("You don't have any profiles yet. Create one to start!"),
            const SizedBox(height: 16),
            ElevatedButton(
                onPressed: () =>
                    adaptiveDialog(context, CreateOrEditProfile(context)),
                child: const Text('Create Profile')),
          ],
        ),
      ),
    );
  }
}
