import 'package:flutter/material.dart';
import 'package:one_clock/one_clock.dart';

class DailyTrackerDigitalClock extends StatelessWidget {
  final Rect compactRect;
  final Rect expandedRect;
  final AnimationController controller;

  const DailyTrackerDigitalClock({
    super.key,
    required this.compactRect,
    required this.expandedRect,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final rectAnimation = RectTween(begin: compactRect, end: expandedRect)
        .animate(CurvedAnimation(parent: controller, curve: Curves.easeInOut));
    return AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          final rect = rectAnimation.value!;
          return Positioned.fromRect(
              rect: rect,
              child: controller.value > .5
                  ? AnalogClock(
                      decoration: BoxDecoration(
                          border: Border.all(width: 3.0, color: Colors.black),
                          color: Colors.transparent,
                          shape: BoxShape.circle),
                      width: rect.width,
                      height: rect.height,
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
