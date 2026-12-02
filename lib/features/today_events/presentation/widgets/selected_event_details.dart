import 'package:flutter/material.dart';
import 'package:app_core/core/mixins/date_formats.dart';
import 'package:app_core/core/utils/enums_type_def.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:ui_kit/widgets/responsive_widgets/widgets.dart';

class SelectedEventDetails extends StatelessWidget with DateFormats {
  final EventEntity event;
  final EventStatus eventStatus;

  SelectedEventDetails({
    super.key,
    required this.event,
    required this.eventStatus,
  });

  @override
  Widget build(BuildContext context) {
    const baseFontSize = 14.0;

    return Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      columnWidths: const {
        0: FlexColumnWidth(1),
        1: FixedColumnWidth(20),
        2: FlexColumnWidth(3),
      },
      children: [
        TableRow(children: [
          const ResponsiveSubtitle(
            'Title',
            fontWeight: FontWeight.w600,
            baseFontSize: baseFontSize,
          ),
          const Text(':'),
          ResponsiveText(event.title),
        ]),
        TableRow(children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 5),
            child: ResponsiveSubtitle(
              'Description',
              fontWeight: FontWeight.w600,
              baseFontSize: baseFontSize,
            ),
          ),
          const Text(':'),
          ResponsiveText(event.description),
        ]),
        if (eventStatus == EventStatus.completed)
          TableRow(children: [
            const ResponsiveSubtitle(
              'Duration',
              fontWeight: FontWeight.w600,
              baseFontSize: baseFontSize,
            ),
            const Text(':'),
            ResponsiveText(
              durationBetweenTwoDates(event.startDateTime, event.endDateTime),
            ),
          ]),
      ],
    );
  }
}
