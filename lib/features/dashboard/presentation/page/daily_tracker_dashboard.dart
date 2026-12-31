import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ui_kit/mixins/dialogs.dart';
import 'package:ui_kit/mixins/loaders.dart';
import 'package:app_core/core/common/sound_effects_player.dart';
import 'package:daily_tracker_feature/core/analytics/daily_tracker_analytics.dart';
import 'package:daily_tracker_feature/core/daily_tracker_router_module.dart';
import 'package:daily_tracker_feature/core/network/daily_tracker_network_cancellation.dart';
import 'package:daily_tracker_feature/domain/repository/session_repository.dart';
import 'package:daily_tracker_feature/features/dashboard/presentation/widgets/check_in_btn.dart';
import 'package:daily_tracker_feature/features/dashboard/presentation/widgets/digital_clock.dart';
import 'package:app_core/core/utils/enums_type_def.dart';

import 'package:app_core/core/device/enums/device_enums.dart';
import 'package:ui_kit/widgets/responsive_widgets/widgets.dart';
import '../../../../domain/entities/event_entity.dart';
import '../../../profile_events/presentation/widgets/create_tracker_event.dart';
import '../../../profile_events/presentation/profile_events.dart';
import '../../../today_events/presentation/today_events_page.dart';
import '../cubit/check_in_status_cubit.dart';
import '../widgets/time_of_day_message.dart';

class DailyTrackerHome extends StatefulWidget {
  const DailyTrackerHome({super.key});

  @override
  State<DailyTrackerHome> createState() => _DailyTrackerHomeState();
}

class _DailyTrackerHomeState extends State<DailyTrackerHome>
    with TickerProviderStateMixin, Loaders, CustomDialogs, WidgetsBindingObserver {
  bool _isCheckingIn = false;

  final GlobalKey _fabKey = GlobalKey();
  final GlobalKey _settingsButtonKey = GlobalKey();

  late final AnimationController controller = AnimationController(
    duration: const Duration(seconds: 1),
    vsync: this,
  );

  @override
  void initState() {
    controller.value = 1;
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<CheckInStatusCubit>().getCheckInStatus());
    super.initState();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<CheckInStatusCubit>().checkForNewDay();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: BlocBuilder<CheckInStatusCubit, CheckInStatusState>(
        builder: (context, state) {
          if (state is CheckInStatusWithChecked) {
            return FloatingActionButton.small(
                onPressed: () => onCreateOfEvent(context),
                child: const Icon(Icons.add));
          }
          return FloatingActionButton(
            key: _fabKey,
            onPressed: () => _showSettingsMenu(_fabKey),
            child: const Icon(Icons.settings),
          );
        },
      ),
      body: _buildTimeOfDay(),
    );
  }

  Widget _buildTimeOfDay() {
    return AdaptiveLayoutBuilder(
      useCachedConfiguration: false,
      builder: (context, deviceType) =>
          BlocConsumer<CheckInStatusCubit, CheckInStatusState>(
              listenWhen: (prev, cur) => cur is CheckInStatusWithChecked,
              listener: (context, state) {
                controller.reverse();
              },
              builder: (context, CheckInStatusState trackState) {
                if (trackState is CheckInStatusWithChecked) {
                  return _buildGreetingStatus(
                      true, PartsOfDay.afternoon, trackState.events,
                      resolutionType: deviceType);
                } else if (trackState is CheckInStatusNotYetChecked) {
                  return _buildGreetingStatus(
                      false, trackState.timeOfDay, <EventEntity>[],
                      resolutionType: deviceType);
                } else {
                  return circularLoader();
                }
              }),
    );
  }

  Widget _buildGreetingStatus(
      bool isCheckedIn, PartsOfDay timeOfDay, List<EventEntity> events,
      {DeviceResolutionType resolutionType =
          DeviceResolutionType.mobilePortrait}) {
    final greetingText = greeting(timeOfDay);
    return Container(
      height: double.infinity,
      width: double.infinity,
      decoration: BoxDecoration(
        image: DecorationImage(
            fit: BoxFit.fill,
            image: AssetImage(resolutionType ==
                    DeviceResolutionType.mobilePortrait
                ? 'packages/daily_tracker_feature/assets/pre_checkin_potrait.png'
                : 'packages/daily_tracker_feature/assets/pre_checkin_background.png')),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final contentWidth = (width - 32).clamp(0.0, 720.0).toDouble();
            final contentLeft = (width - contentWidth) / 2;
            final greetingFontSize =
                (width * .075).clamp(26.0, 46.0).toDouble();
            final greetingStyle =
                Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: greetingFontSize,
                      color: Colors.white,
                      fontFamily: GoogleFonts.notoSerif().fontFamily,
                    );
            final textPainter = TextPainter(
              text: TextSpan(text: greetingText, style: greetingStyle),
              maxLines: 2,
              textDirection: TextDirection.ltr,
            )..layout(maxWidth: contentWidth);
            final greetingHeight = textPainter.height;
            final gap = (height * .035).clamp(10.0, 24.0).toDouble();
            final availableForControls = (height - greetingHeight - gap * 2)
                .clamp(112.0, 330.0)
                .toDouble();
            final clockSize = (height * .30)
                .clamp(56.0, availableForControls / 2)
                .clamp(56.0, 180.0)
                .toDouble();
            final buttonSize = (height * .30)
                .clamp(56.0, availableForControls - clockSize)
                .clamp(56.0, 150.0)
                .toDouble();
            final expandedHeight =
                greetingHeight + clockSize + buttonSize + gap * 2;
            final expandedTop = ((height - expandedHeight) / 2)
                .clamp(8.0, double.infinity)
                .toDouble();
            final greetingRect = Rect.fromLTWH(
              contentLeft,
              expandedTop,
              contentWidth,
              greetingHeight,
            );
            final clockRect = Rect.fromLTWH(
              (width - clockSize) / 2,
              greetingRect.bottom + gap,
              clockSize,
              clockSize,
            );
            final checkInRect = Rect.fromLTWH(
              (width - buttonSize) / 2,
              clockRect.bottom + gap,
              buttonSize,
              buttonSize,
            );

            const compactHeight = 48.0;
            const compactGap = 8.0;
            final compactClockWidth =
                (contentWidth * .36).clamp(96.0, 160.0).toDouble();
            final compactActionWidth =
                ((contentWidth - compactClockWidth - compactGap * 2) / 2)
                    .clamp(56.0, 112.0)
                    .toDouble();
            final compactRowWidth =
                compactClockWidth + compactActionWidth * 2 + compactGap * 2;
            final compactLeft = (width - compactRowWidth) / 2;
            final compactClockRect =
                Rect.fromLTWH(compactLeft, 8, compactClockWidth, compactHeight);
            final settingsRect = Rect.fromLTWH(
              compactClockRect.right + compactGap,
              8,
              compactActionWidth,
              compactHeight,
            );
            final eventsRect = Rect.fromLTWH(
              settingsRect.right + compactGap,
              8,
              compactActionWidth,
              compactHeight,
            );

            return Stack(
              children: [
                DailyTrackerDigitalClock(
                  compactRect: compactClockRect,
                  expandedRect: clockRect,
                  controller: controller,
                ),
                TimeOfDayMessage(
                  title: greetingText,
                  compactRect: settingsRect,
                  expandedRect: greetingRect,
                  expandedFontSize: greetingFontSize,
                  onSettingsTap: () => _showSettingsMenu(_settingsButtonKey),
                  controller: controller,
                  buttonKey: _settingsButtonKey,
                ),
                CheckInBtn(
                  compactRect: eventsRect,
                  expandedRect: checkInRect,
                  callback: isCheckedIn ? showEvents : onCheckIn,
                  controller: controller,
                ),
                if (isCheckedIn)
                  Positioned(
                    top: compactClockRect.bottom + 12,
                    left: 16,
                    right: 16,
                    bottom: 10,
                    child: TodayEventsPage(events),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  String greeting(PartsOfDay timeOfDay) {
    return switch (timeOfDay) {
      PartsOfDay.morning => 'Good Morning',
      PartsOfDay.afternoon => 'Good After Noon',
      PartsOfDay.evening => 'Good Evening',
      PartsOfDay.night => 'Good Night',
      PartsOfDay.allDay => '',
      PartsOfDay.customTime => '',
    };
  }

  void onCreateOfEvent(BuildContext context) {
    adaptiveDialog(context, const CreateOrUpdatedProfileEvent());
  }

  void onCheckIn() async {
    if (!mounted || _isCheckingIn) return;
    _isCheckingIn = true;
    try {
      await context.read<CheckInStatusCubit>().checkIn();
      await SoundEffectsPlayer.play('asset/sound_effects/check_in.mp3');
    } finally {
      _isCheckingIn = false;
    }
  }

  void showEvents() {
    adaptiveDialog(context, ProfileEventsView(context), scrollable: false);
  }

  void _showSettingsMenu(GlobalKey buttonKey) {
    final RenderBox renderBox =
        buttonKey.currentContext!.findRenderObject() as RenderBox;
    final position = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy - size.height * 2.5,
        position.dx + size.width,
        position.dy,
      ),
      items: [
        const PopupMenuItem(
          value: 'profile',
          child: Text('Change Profile'),
        ),
        const PopupMenuItem(
          value: 'logout',
          child: Text('Logout'),
        ),
      ],
    ).then((value) {
      if (value == 'profile') {
        _onProfileChange();
      } else if (value == 'logout') {
        _onLogout();
      }
    });
  }

  void _onProfileChange() {
    context.go(DailyTrackerRouterModule.profilesPath);
  }

  void _onLogout() async {
    GetIt.instance<DailyTrackerAnalytics>().logLogout();
    await GetIt.instance<SessionRepository>().clearSession();
    if (mounted) {
      context.go(DailyTrackerRouterModule.logInPath);
    }
    DailyTrackerNetworkCancellation.cancelAllRequests();
  }
}
