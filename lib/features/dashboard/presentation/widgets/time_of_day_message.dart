import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ui_kit/widgets/responsive_widgets/widgets.dart';

class TimeOfDayMessage extends StatelessWidget {
  final String title;
  final Rect compactRect;
  final Rect expandedRect;
  final double expandedFontSize;
  final VoidCallback onSettingsTap;
  final AnimationController controller;
  final Key? buttonKey;

  const TimeOfDayMessage({
    super.key,
    required this.title,
    required this.compactRect,
    required this.expandedRect,
    required this.expandedFontSize,
    required this.onSettingsTap,
    required this.controller,
    this.buttonKey,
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
                  ? Text(title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: expandedFontSize,
                          color: Colors.white,
                          fontFamily: GoogleFonts.notoSerif().fontFamily))
                  : Container(
                      // width: 200,
                      alignment: Alignment.center,
                      child: AdaptiveResponsiveButton(
                          key: buttonKey,
                          onPressed: onSettingsTap,
                          baseFontSize: 14,
                          text: 'Settings',
                          icon: Icons.settings)));
        });
  }
}
