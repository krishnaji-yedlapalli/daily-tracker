import 'package:flutter/material.dart';
import 'package:sample_latest/core/device/config/device_configurations.dart';
import 'package:sample_latest/shared/widgets/responsive_widgets/widgets.dart';
import 'package:simple_ripple_animation/simple_ripple_animation.dart';

class CheckInBtn extends StatefulWidget {
  final ({double top, double left}) position;
  final VoidCallback callback;
  final AnimationController controller;

  const CheckInBtn(
      {super.key,
      required this.position,
      required this.callback,
      required this.controller});

  @override
  State<CheckInBtn> createState() => CheckInBtnState();
}

class CheckInBtnState extends State<CheckInBtn> {
  late Animation<Rect?> _rectAnimation;

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    final checkInButtonSize = DeviceConfiguration.getResponsiveIconSize(100);

    _rectAnimation = RectTween(
      begin: Rect.fromLTWH(size.width - 170, 5, 150, 50),
      end: Rect.fromLTWH(widget.position.left, widget.position.top,
          checkInButtonSize, checkInButtonSize),
    ).animate(CurvedAnimation(
      parent: widget.controller,
      curve: Curves.easeInOut,
    ));

    return AnimatedBuilder(
        animation: widget.controller,
        builder: (context, child) {
          return Positioned.fromRect(
              rect: _rectAnimation.value!,
              child: _rectAnimation.value!.top > 100
                  ? RippleAnimation(
                      color: Colors.lightGreenAccent,
                      delay: const Duration(milliseconds: 300),
                      repeat: true,
                      minRadius: checkInButtonSize / 2,
                      ripplesCount: 6,
                      duration: const Duration(milliseconds: 6 * 300),
                      child: InkResponse(
                        onTap: widget.callback,
                        child: Container(
                            decoration: const BoxDecoration(
                                color: Colors.white, shape: BoxShape.circle),
                            child: Image.asset(
                              'packages/daily_tracker_feature/assets/daily_tracker_check_in.png',
                              height: checkInButtonSize,
                              width: checkInButtonSize,
                            )),
                      ),
                    )
                  : Container(
                      alignment: Alignment.center,
                      child: AdaptiveResponsiveButton(
                        onPressed: widget.callback,
                        text: 'Events',
                        icon: Icons.event,
                        baseFontSize: 14,
                      ),
                    ));
        });
  }
}
