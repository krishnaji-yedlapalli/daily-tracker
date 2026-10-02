import 'package:flutter/material.dart';
import 'package:app_core/core/utils/enums_type_def.dart';
import 'package:ui_kit/widgets/responsive_widgets/widgets.dart';

class SelectedEventActions extends StatelessWidget {
  final EventStatus eventStatus;
  final ValueChanged<EventActionType> onAction;

  const SelectedEventActions({
    super.key,
    required this.eventStatus,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final isIgnore =
        eventStatus == EventStatus.completed || eventStatus == EventStatus.skip;

    const baseFontSize = 12.0;

    return Wrap(
      spacing: 10,
      children: [
        AdaptiveResponsiveButton(
          onPressed: isIgnore ? null : () => onAction(EventActionType.skip),
          text: 'Skip',
          baseFontSize: baseFontSize,
          icon: Icons.delete,
        ),
        AdaptiveResponsiveButton(
          onPressed: isIgnore ? null : () => onAction(EventActionType.edit),
          text: 'Edit',
          baseFontSize: baseFontSize,
          icon: Icons.edit,
        ),
        AdaptiveResponsiveButton(
          onPressed:
              isIgnore ? null : () => onAction(EventActionType.completed),
          text: 'Complete',
          baseFontSize: baseFontSize,
          icon: Icons.disc_full,
        ),
      ],
    );
  }
}
