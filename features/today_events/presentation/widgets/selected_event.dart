import 'package:flutter/material.dart';
import 'package:sample_latest/core/device/config/device_configurations.dart';
import 'package:sample_latest/core/mixins/date_formats.dart';
import '../../../../../../../shared/mixins/dialogs.dart';
import 'package:sample_latest/core/mixins/helper_methods.dart';
import 'package:sample_latest/features/daily_tracker/data/model/action_event.dart';
import 'package:sample_latest/features/daily_tracker/domain/entities/event_entity.dart';
import 'package:sample_latest/features/daily_tracker/features/today_events/presentation/widgets/reminder_dialog.dart';
import 'package:simple_ripple_animation/simple_ripple_animation.dart';
import 'package:stop_watch_timer/stop_watch_timer.dart';

import '../../../../../../../shared/widgets/responsive_widgets/widgets.dart';
import '../../../../../../core/utils/enums_type_def.dart';

class SelectedEventView extends StatefulWidget {
  final EventEntity selectedEvent;
  final ValueChanged<EventActionType> callBack;

  const SelectedEventView(this.selectedEvent, this.callBack, {super.key});

  @override
  State<SelectedEventView> createState() => _SelectedEventViewState();
}

class _SelectedEventViewState extends State<SelectedEventView>
    with DateFormats, CustomDialogs {
  late EventStatus eventStatus;
  late StopWatchTimer _stopWatchTimer;

  @override
  void initState() {
    eventStatus = HelperMethods.enumFromString(
            EventStatus.values, widget.selectedEvent.status) ??
        EventStatus.pending;

    if (eventStatus == EventStatus.inProgress &&
        widget.selectedEvent.startDateTime != null) {
      final milliSeconds = DateTime.now()
          .difference(DateTime.fromMillisecondsSinceEpoch(
              widget.selectedEvent.startDateTime!))
          .inMilliseconds;
      _stopWatchTimer =
          StopWatchTimer(presetMillisecond: milliSeconds); // Create instance.
      _stopWatchTimer.onStartTimer();
    } else {
      _stopWatchTimer = StopWatchTimer();
    }
    super.initState();
  }

  @override
  void didUpdateWidget(covariant SelectedEventView oldWidget) {
    eventStatus = HelperMethods.enumFromString(
            EventStatus.values, widget.selectedEvent.status) ??
        EventStatus.pending;
    _stopWatchTimer.clearPresetTime();
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() async {
    super.dispose();
    await _stopWatchTimer.dispose(); // Need to call dispose function.
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: const BorderRadius.all(Radius.circular(10)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildDetails(),
          widget.selectedEvent.eventType != EventDayType.action.name
              ? _buildStartAndEnd()
              : _buildActionCheckList(),
          _buildActions()
        ],
      ),
    );
  }

  Widget _buildDetails() {
    // var labelStyle = const TextStyle(fontSize: 16, fontWeight: FontWeight.bold);
    //
    // var valueStyle = const TextStyle(fontSize: 16, fontWeight: FontWeight.w300);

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
          ResponsiveText(widget.selectedEvent.title)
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
          ResponsiveText(
            widget.selectedEvent.description,
          )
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
              durationBetweenTwoDates(widget.selectedEvent.startDateTime,
                  widget.selectedEvent.endDateTime),
            )
          ]),
      ],
    );
  }

  Widget _buildActionCheckList() {
    return LayoutBuilder(builder: (context, constraints) {
      return Align(
        alignment: Alignment.topLeft,
        child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.start,
            alignment: WrapAlignment.start,
            runSpacing: 10,
            children: widget.selectedEvent.actionCheckList
                .map((e) => SizedBox(
                    width: constraints.maxWidth / 2,
                    child: CheckboxListTile(
                        value: e.isSelected,
                        title: Text(e.label),
                        onChanged: (value) => onActionSelection(value, e))))
                .toList()),
      );
    });
  }

  Widget _buildStartAndEnd() {
    final color = rippleColor;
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
          onTap: onTimerStartOrStop,
          child: Container(
              height: timerButtonSize,
              width: timerButtonSize,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.5),
                    shape: BoxShape.circle),
                child: Wrap(
                  direction: Axis.vertical,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  children: [
                    _buildTimer(),
                    ResponsiveSubtitle(eventStatusTitle,
                        fontWeight: FontWeight.bold)
                  ],
                ),
              )),
        ),
      ),
    );
  }

  Widget _buildTimer() {
    return StreamBuilder<int>(
        stream: _stopWatchTimer.rawTime,
        initialData: _stopWatchTimer.rawTime.value,
        builder: (context, snap) {
          final value = snap.data!;
          final displayTime = StopWatchTimer.getDisplayTime(value,
              hours: false, milliSecond: false);
          return ResponsiveSubtitle(displayTime, fontWeight: FontWeight.w600);
        });
  }

  Widget _buildActions() {
    final isIgnore =
        eventStatus == EventStatus.completed || eventStatus == EventStatus.skip;

    const baseFontSize = 12.0;

    return Wrap(
      spacing: 10,
      children: [
        AdaptiveResponsiveButton(
            onPressed:
                isIgnore ? null : () => widget.callBack(EventActionType.skip),
            text: 'Skip',
            baseFontSize: baseFontSize,
            icon: Icons.delete),
        AdaptiveResponsiveButton(
            onPressed:
                isIgnore ? null : () => widget.callBack(EventActionType.edit),
            text: 'Edit',
            baseFontSize: baseFontSize,
            icon: Icons.edit),
        AdaptiveResponsiveButton(
            onPressed: isIgnore
                ? null
                : () => widget.callBack(EventActionType.completed),
            text: 'Complete',
            baseFontSize: baseFontSize,
            icon: Icons.disc_full),
      ],
    );
  }

  void onActionSelection(bool? value, ActionEventModel event) {
    setState(() {
      event.isSelected = value ?? false;
    });
  }

  void onTimerStartOrStop() {
    if (eventStatus == EventStatus.pending) {
      // Show reminder dialog if needed
      if (widget.selectedEvent.actionCheckList.isNotEmpty) {
        adaptiveDialog(context,
            ReminderDialog(actions: widget.selectedEvent.actionCheckList));
      }

      // Start timer
      _stopWatchTimer.onStartTimer();
      setState(() {
        eventStatus = EventStatus.inProgress;
        widget.selectedEvent.status = EventStatus.inProgress.name;
      });
      widget.callBack(EventActionType.inProgress);
    } else if (eventStatus == EventStatus.inProgress) {
      _stopWatchTimer.onStopTimer();
      setState(() {
        eventStatus = EventStatus.completed;
        widget.selectedEvent.status = EventStatus.completed.name;
      });
      widget.callBack(EventActionType.completed);
    }
  }

  String get eventStatusTitle {
    return switch (eventStatus) {
      EventStatus.inProgress => 'End',
      EventStatus.pending => 'Start',
      EventStatus.completed => 'Completed',
      EventStatus.skip => 'Omitted',
    };
  }

  Color get rippleColor {
    return switch (eventStatus) {
      EventStatus.inProgress => Colors.orange,
      EventStatus.pending => Colors.blue,
      EventStatus.completed => Colors.green,
      EventStatus.skip => Colors.red,
    };
  }
}
