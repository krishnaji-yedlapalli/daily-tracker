import 'package:flutter/material.dart';
import 'package:ui_kit/widgets/responsive_widgets/widgets.dart';
import 'package:simple_ripple_animation/simple_ripple_animation.dart';

class CheckInBtn extends StatelessWidget {
  final Rect compactRect;
  final Rect expandedRect;
  final VoidCallback callback;
  final AnimationController controller;

  const CheckInBtn({
    super.key,
    required this.compactRect,
    required this.expandedRect,
    required this.callback,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final rectAnimation = RectTween(begin: compactRect, end: expandedRect)
        .animate(CurvedAnimation(parent: controller, curve: Curves.easeInOut));

    return AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          return Positioned.fromRect(
              rect: rectAnimation.value!,
              child: controller.value > .5
                  ? RippleAnimation(
                      color: Colors.lightGreenAccent,
                      delay: const Duration(milliseconds: 300),
                      repeat: true,
                      minRadius: rectAnimation.value!.width / 2,
                      ripplesCount: 6,
                      duration: const Duration(milliseconds: 6 * 300),
                      child: InkResponse(
                        onTap: callback,
                        child: Container(
                            decoration: const BoxDecoration(
                                color: Colors.white, shape: BoxShape.circle),
                            child: Image.asset(
                              'packages/daily_tracker_feature/assets/daily_tracker_check_in.png',
                              height: rectAnimation.value!.height,
                              width: rectAnimation.value!.width,
                            )),
                      ),
                    )
                  : Container(
                      alignment: Alignment.center,
                      child: AdaptiveResponsiveButton(
                        onPressed: callback,
                        text: 'Events',
                        icon: Icons.event,
                        baseFontSize: 14,
                      ),
                    ));
        });
  }
}
