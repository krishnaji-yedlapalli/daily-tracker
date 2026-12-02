import 'package:flutter/material.dart';
import 'package:app_core/core/device/enums/device_enums.dart';
import 'package:ui_kit/widgets/responsive_widgets/widgets.dart';

/// Resolution-aware shell: mobile portrait replaces list with detail;
/// all other resolutions use side-by-side master–detail.
class TodayEventsLayout extends StatelessWidget {
  final Widget listPane;
  final Widget detailPane;
  final bool hasAnyEvents;
  final bool showDetailOnMobile;
  final VoidCallback onMobileBack;
  final Animation<double> opacityAnimation;
  final Animation<double> sizeAnimation;

  const TodayEventsLayout({
    super.key,
    required this.listPane,
    required this.detailPane,
    required this.hasAnyEvents,
    required this.showDetailOnMobile,
    required this.onMobileBack,
    required this.opacityAnimation,
    required this.sizeAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return AdaptiveLayoutBuilder(
      builder: (context, deviceResolutionType) {
        final isMobilePortrait =
            deviceResolutionType == DeviceResolutionType.mobilePortrait;

        if (isMobilePortrait) {
          return _MobileReplaceLayout(
            listPane: listPane,
            detailPane: detailPane,
            showDetail: showDetailOnMobile && hasAnyEvents,
            onBack: onMobileBack,
            opacityAnimation: opacityAnimation,
            sizeAnimation: sizeAnimation,
          );
        }

        return _DesktopMasterDetail(
          listPane: listPane,
          detailPane: detailPane,
          hasAnyEvents: hasAnyEvents,
          opacityAnimation: opacityAnimation,
          sizeAnimation: sizeAnimation,
        );
      },
    );
  }
}

class _DesktopMasterDetail extends StatelessWidget {
  final Widget listPane;
  final Widget detailPane;
  final bool hasAnyEvents;
  final Animation<double> opacityAnimation;
  final Animation<double> sizeAnimation;

  const _DesktopMasterDetail({
    required this.listPane,
    required this.detailPane,
    required this.hasAnyEvents,
    required this.opacityAnimation,
    required this.sizeAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(flex: 5, child: listPane),
        if (hasAnyEvents)
          Expanded(
            flex: 7,
            child: FadeTransition(
              opacity: opacityAnimation,
              child: SizeTransition(
                sizeFactor: sizeAnimation,
                axisAlignment: 0.0,
                child: detailPane,
              ),
            ),
          ),
      ],
    );
  }
}

class _MobileReplaceLayout extends StatelessWidget {
  final Widget listPane;
  final Widget detailPane;
  final bool showDetail;
  final VoidCallback onBack;
  final Animation<double> opacityAnimation;
  final Animation<double> sizeAnimation;

  const _MobileReplaceLayout({
    required this.listPane,
    required this.detailPane,
    required this.showDetail,
    required this.onBack,
    required this.opacityAnimation,
    required this.sizeAnimation,
  });

  @override
  Widget build(BuildContext context) {
    if (!showDetail) {
      return listPane;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            icon: const Icon(Icons.arrow_back),
            color: Colors.white,
            onPressed: onBack,
            tooltip: 'Back',
          ),
        ),
        Expanded(
          child: FadeTransition(
            opacity: opacityAnimation,
            child: SizeTransition(
              sizeFactor: sizeAnimation,
              axisAlignment: 0.0,
              child: detailPane,
            ),
          ),
        ),
      ],
    );
  }
}
