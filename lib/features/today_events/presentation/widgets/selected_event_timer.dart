import 'package:flutter/material.dart';
import 'package:app_core/core/device/config/device_configurations.dart';
import 'package:app_core/core/utils/enums_type_def.dart';
import 'package:simple_ripple_animation/simple_ripple_animation.dart';
import 'package:stop_watch_timer/stop_watch_timer.dart';
import 'package:ui_kit/widgets/responsive_widgets/widgets.dart';

class SelectedEventTimer extends StatelessWidget {
  final EventStatus eventStatus;
  final StopWatchTimer stopWatchTimer;
  final VoidCallback onTap;

  const SelectedEventTimer({
    super.key,
    required this.eventStatus,
    required this.stopWatchTimer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = _rippleColor;
    final timerButtonSize = DeviceConfiguration.getResponsiveIconSize(120);

    return RippleAnimation(
      color: color,
      delay: const Duration(milliseconds: 300),
      repeat: true,
      minRadius: timerButtonSize / 2,
      ripplesCount: 6,
      duration: const Duration(milliseconds: 6 * 300),
      child: ColoredBox(
        color: Colors.transparent,
        child: InkResponse(
          onTap: onTap,
          child: Container(
            height: timerButtonSize,
            width: timerButtonSize,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: Wrap(
                direction: Axis.vertical,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                children: [
                  _TimerDisplay(stopWatchTimer: stopWatchTimer),
                  ResponsiveSubtitle(
                    _eventStatusTitle,
                    fontWeight: FontWeight.bold,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String get _eventStatusTitle {
    return switch (eventStatus) {
      EventStatus.inProgress => 'End',
      EventStatus.pending => 'Start',
      EventStatus.completed => 'Completed',
      EventStatus.skip => 'Omitted',
    };
  }

  Color get _rippleColor {
    return switch (eventStatus) {
      EventStatus.inProgress => Colors.orange,
      EventStatus.pending => Colors.blue,
      EventStatus.completed => Colors.green,
      EventStatus.skip => Colors.red,
    };
  }
}

class _TimerDisplay extends StatelessWidget {
  final StopWatchTimer stopWatchTimer;

  const _TimerDisplay({required this.stopWatchTimer});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: stopWatchTimer.rawTime,
      initialData: stopWatchTimer.rawTime.value,
      builder: (context, snap) {
        final value = snap.data!;
        final displayTime = StopWatchTimer.getDisplayTime(
          value,
          hours: value > 3600000,
          milliSecond: false,
        );
        return ResponsiveSubtitle(displayTime, fontWeight: FontWeight.w600);
      },
    );
  }
}
