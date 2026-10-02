import 'package:flutter/material.dart';
import 'package:app_core/core/device/config/device_configurations.dart';
import 'package:app_core/core/device/enums/device_enums.dart';
import 'package:ui_kit/mixins/dialogs.dart';
import 'package:app_core/core/mixins/helper_methods.dart';
import 'package:daily_tracker_feature/data/model/action_event.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/features/today_events/presentation/widgets/reminder_dialog.dart';
import 'package:daily_tracker_feature/features/today_events/presentation/widgets/selected_event_actions.dart';
import 'package:daily_tracker_feature/features/today_events/presentation/widgets/selected_event_checklist.dart';
import 'package:daily_tracker_feature/features/today_events/presentation/widgets/selected_event_details.dart';
import 'package:daily_tracker_feature/features/today_events/presentation/widgets/selected_event_timer.dart';
import 'package:stop_watch_timer/stop_watch_timer.dart';
import 'package:app_core/core/utils/enums_type_def.dart';

class SelectedEventView extends StatefulWidget {
  final EventEntity selectedEvent;
  final ValueChanged<EventActionType> callBack;

  const SelectedEventView(this.selectedEvent, this.callBack, {super.key});

  @override
  State<SelectedEventView> createState() => _SelectedEventViewState();
}

class _SelectedEventViewState extends State<SelectedEventView>
    with CustomDialogs {
  late EventStatus eventStatus;
  late StopWatchTimer _stopWatchTimer;

  @override
  void initState() {
    eventStatus = HelperMethods.enumFromString(
            EventStatus.values, widget.selectedEvent.status) ??
        EventStatus.pending;

    final startDateTime = widget.selectedEvent.startDateTime;
    if (eventStatus == EventStatus.inProgress && startDateTime != null) {
      final milliSeconds =
          DateTime.now().difference(startDateTime).inMilliseconds;
      _stopWatchTimer = StopWatchTimer(presetMillisecond: milliSeconds);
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
    await _stopWatchTimer.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobilePortrait = DeviceConfiguration.resolutionType ==
        DeviceResolutionType.mobilePortrait;

    final content = Column(
      mainAxisAlignment: isMobilePortrait
          ? MainAxisAlignment.start
          : MainAxisAlignment.spaceAround,
      mainAxisSize: isMobilePortrait ? MainAxisSize.min : MainAxisSize.max,
      children: [
        SelectedEventDetails(
          event: widget.selectedEvent,
          eventStatus: eventStatus,
        ),
        const SizedBox(height: 16),
        widget.selectedEvent.eventType != EventDayType.action.name
            ? SelectedEventTimer(
                eventStatus: eventStatus,
                stopWatchTimer: _stopWatchTimer,
                onTap: onTimerStartOrStop,
              )
            : SelectedEventChecklist(
                actions: widget.selectedEvent.actionCheckList,
                onChanged: onActionSelection,
              ),
        const SizedBox(height: 16),
        SelectedEventActions(
          eventStatus: eventStatus,
          onAction: widget.callBack,
        ),
      ],
    );

    return Container(
      margin: EdgeInsets.only(left: isMobilePortrait ? 0 : 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: const BorderRadius.all(Radius.circular(10)),
      ),
      child: isMobilePortrait
          ? SingleChildScrollView(child: content)
          : content,
    );
  }

  void onActionSelection(bool? value, ActionEventModel event) {
    setState(() {
      event.isSelected = value ?? false;
    });
  }

  void onTimerStartOrStop() {
    if (eventStatus == EventStatus.pending) {
      if (widget.selectedEvent.actionCheckList.isNotEmpty) {
        adaptiveDialog(
          context,
          ReminderDialog(actions: widget.selectedEvent.actionCheckList),
        );
      }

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
}
