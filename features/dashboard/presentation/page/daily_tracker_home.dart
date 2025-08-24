import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:sample_latest/core/common/logger/debug_log.dart';
import 'package:sample_latest/core/device/config/device_configurations.dart';
import 'package:sample_latest/core/mixins/dialogs.dart';
import 'package:sample_latest/core/mixins/loaders.dart';
import 'package:sample_latest/features/daily_tracker/core/daily_tracker_router_module.dart';
import 'package:sample_latest/features/daily_tracker/core/services/session_manager.dart';
import 'package:sample_latest/features/daily_tracker/features/dashboard/presentation/widgets/check_in_btn.dart';
import 'package:sample_latest/features/daily_tracker/features/events/presentation/create_tracker_event.dart';
import 'package:sample_latest/features/daily_tracker/features/dashboard/presentation/widgets/digital_clock.dart';
import 'package:sample_latest/features/daily_tracker/features/events/presentation/existing_events.dart';
import 'package:sample_latest/features/daily_tracker/presentation/screens/today_events.dart';
import 'package:sample_latest/core/utils/enums_type_def.dart';

import '../../../../../../core/device/enums/device_enums.dart';
import '../../../../../../core/device/widgets/adaptive_layout_builder.dart';
import '../../../../domain/entities/event_entity.dart';
import '../../../../presentation/screens/today_events_page.dart';
import '../widgets/time_of_day_message.dart';
import '../../../greetings/presentation/cubit/check_in_status_cubit.dart';

class DailyTrackerHome extends StatefulWidget {
  const DailyTrackerHome({super.key});

  @override
  State<DailyTrackerHome> createState() => _DailyTrackerHomeState();
}

class _DailyTrackerHomeState extends State<DailyTrackerHome>
    with TickerProviderStateMixin, Loaders, CustomDialogs {
  final player = AudioPlayer();

  final GlobalKey _fabKey = GlobalKey();
  final GlobalKey _settingsButtonKey = GlobalKey();

  late final AnimationController controller = AnimationController(
    duration: const Duration(seconds: 1),
    vsync: this,
  );

  @override
  void initState() {
    controller.value = 1;
    // context.read<DailyTrackerStatusBloc>().getCheckInStatus();
    context.read<CheckInStatusCubit>().getCheckInStatus();

    super.initState();
  }

  @override
  void dispose() {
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
                // : const Text('Create Event'),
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
      builder: (context, deviceType) =>
          BlocBuilder<CheckInStatusCubit, CheckInStatusState>(
              buildWhen: (oldState, currentState) {
        if (currentState is CheckInStatusWithChecked) {
          controller.reverse();
        }
        return true;
      }, builder: (context, CheckInStatusState trackState) {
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
      {DeviceResolutionType resolutionType = DeviceResolutionType.mobilePortrait}) {
    var greetingText = greeting(timeOfDay);
    TextPainter textPainter = TextPainter(
      text: TextSpan(
        text: greetingText,
        style: Theme.of(context).textTheme.displayLarge?.copyWith(
            fontSize: DeviceConfiguration.getResponsiveFontSize(40),
            color: Colors.white,
            fontFamily: GoogleFonts.notoSerif().fontFamily),
      ),
      maxLines: 2, // Set maxLines to control height based on lines
      textDirection: TextDirection.ltr,
    );
    // Layout the text with an infinite width
    textPainter.layout(maxWidth: double.infinity);

    double timerHeight = 200;
    double textInHeight = textPainter.size.height;

    var clockSize = DeviceConfiguration.getResponsiveIconSize(130);
    var checkInButtonSize = DeviceConfiguration.getResponsiveIconSize(150);

    var totalHeight = timerHeight + checkInButtonSize + textInHeight + 20;
    var size = MediaQuery.of(context).size;
    var firstItemTopPosition = (size.height - totalHeight) / 2;

    return Container(
      height: double.infinity,
      width: double.infinity,
      decoration: BoxDecoration(
        image: DecorationImage(
          fit: BoxFit.fill,
            image: AssetImage(resolutionType == DeviceResolutionType.mobilePortrait
                ? 'asset/daily_tracker/pre_checkin_potrait.png'
                : 'asset/daily_tracker/pre_checkin_background.png')),
      ),
      child: Stack(
        children: [
          DailyTrackerDigitalClock(
            position: (
              top: 50,
              left: (size.width / 2) - (clockSize / 2),
            ),
            controller: controller,
            clockSize: clockSize,
          ),
          TimeOfDayMessage(
            title: greetingText,
            position: (
              top: firstItemTopPosition + timerHeight + 10,
              left: size.width / 2 - textPainter.size.width / 2
            ),
            callback: () {},
            onSettingsTap: () => _showSettingsMenu(_settingsButtonKey),
            textSizeDetails: textPainter.size,
            controller: controller,
            buttonKey: _settingsButtonKey,
          ),
          CheckInBtn(
            position: (
              top: firstItemTopPosition + timerHeight + textInHeight + 20,
              left: (size.width / 2) - (checkInButtonSize / 2)
            ),
            callback: isCheckedIn ? showEvents : onCheckIn,
            controller: controller,
          ),
          if (isCheckedIn)
            Positioned(top: 60, left:16, right: 16, bottom: 10, child: TodayEventsPage(events))
        ],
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
    adaptiveDialog(context, const CreateDailyTrackerEvent());
  }

  void onCheckIn() async {
    await controller.reverse();
    if (mounted) context.read<CheckInStatusCubit>().checkIn();
    final duration = await player.setAsset(// Load a URL
        'asset/sound_effects/check_in.mp3');
    player.play();
  }

  void showEvents() {
    adaptiveDialog(context, ExistingEventsView(context));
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
    await GetIt.instance<SessionManager>().clear();
    if (mounted) {
      context.go(DailyTrackerRouterModule.logInPath);
    }
  }
}
