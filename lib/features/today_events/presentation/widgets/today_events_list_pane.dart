import 'package:flutter/material.dart';
import 'package:app_core/core/device/config/device_configurations.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/features/today_events/presentation/widgets/reminders_actions_checklist.dart';
import 'package:ui_kit/widgets/responsive_widgets/widgets.dart';

class TodayEventsListPane extends StatelessWidget {
  final TabController tabController;
  final List<EventEntity> reminders;
  final List<EventEntity> actions;
  final int selectedReminderIndex;
  final ValueChanged<int> onSelectionOfEvent;

  const TodayEventsListPane({
    super.key,
    required this.tabController,
    required this.reminders,
    required this.actions,
    required this.selectedReminderIndex,
    required this.onSelectionOfEvent,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: DeviceConfiguration.getResponsivePadding(base: 8.0),
          child: const ResponsiveTitle(
            'Today Events',
            fontWeight: FontWeight.bold,
            baseFontSize: 14,
          ),
        ),
        Expanded(
          child: Column(
            children: [
              TabBar(
                controller: tabController,
                dividerColor: Colors.orange,
                indicatorColor: Colors.orange,
                labelColor: Colors.orange,
                unselectedLabelColor: Colors.white,
                tabs: const [
                  Tab(text: 'Reminders'),
                  Tab(text: 'Action Checklist'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: tabController,
                  children: [
                    ActionsChecklistView(
                      key: const Key('reminders'),
                      reminders,
                      onSelectionOfEvent,
                      groupFinished: true,
                      selectedEventIndex: selectedReminderIndex,
                    ),
                    ActionsChecklistView(
                      key: const Key('actions'),
                      actions,
                      onSelectionOfEvent,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
