import 'package:flutter/material.dart';
import 'package:one_clock/one_clock.dart';
import 'package:sample_latest/core/device/config/device_configurations.dart';

class DailyTrackerDigitalClock extends StatefulWidget {
  final ({double top, double left}) position;
  final AnimationController controller;
  final double clockSize;

  const DailyTrackerDigitalClock(
      {super.key,
      required this.position,
      required this.controller,
      required this.clockSize});

  @override
  State<DailyTrackerDigitalClock> createState() =>
      DailyTrackerDigitalClockState();
}

class DailyTrackerDigitalClockState extends State<DailyTrackerDigitalClock>
    with TickerProviderStateMixin {
  late Animation<Rect?> _rectAnimation;

  @override
  void initState() {
    _rectAnimation = RectTween(
      begin: const Rect.fromLTWH(50, 5, 100, 50),
      end: Rect.fromLTWH(widget.position.left, widget.position.top,
          widget.clockSize, widget.clockSize),
    ).animate(CurvedAnimation(
      parent: widget.controller,
      curve: Curves.easeInOut,
    ));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
        animation: widget.controller,
        builder: (context, child) {
          final rect = _rectAnimation.value;
          if (rect == null) {
            return const SizedBox.shrink();
          }

          final switchPoint = 10 + (widget.position.top - 10) / 2;

          return Positioned.fromRect(
              rect: rect,
              child: rect.top > switchPoint
                  ? AnalogClock(
                      decoration: BoxDecoration(
                          border: Border.all(width: 3.0, color: Colors.black),
                          color: Colors.transparent,
                          shape: BoxShape.circle),
                      width: widget.clockSize,
                      height: widget.clockSize,
                      isLive: true,
                      hourHandColor: Colors.black,
                      minuteHandColor: Colors.black,
                      showSecondHand: true,
                      numberColor: Colors.black87,
                      showNumbers: true,
                      showAllNumbers: false,
                      textScaleFactor: 1,
                      showTicks: true,
                      showDigitalClock: false,
                      // datetime: DateTime(2019, 1, 1, 9, 12, 15),
                    )
                  : DigitalClock(
                      showSeconds: true,
                      isLive: true,
                      digitalClockTextColor: Colors.white,
                      textScaleFactor: 1.5,
                      decoration: const BoxDecoration(
                        color: Colors.transparent,
                      ),
                      datetime: DateTime.now()));
        });
  }
}
