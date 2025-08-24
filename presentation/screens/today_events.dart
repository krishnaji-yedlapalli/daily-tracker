import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample_latest/core/common/logger/debug_log.dart';
import 'package:sample_latest/core/device/config/device_configurations.dart';
import 'package:sample_latest/core/device/widgets/responsive_widgets.dart';
import 'package:sample_latest/features/daily_tracker/domain/entities/event_entity.dart';
import 'package:sample_latest/core/mixins/dialogs.dart';
import 'package:sample_latest/core/mixins/helper_widgets_mixin.dart';
import 'package:sample_latest/features/daily_tracker/features/events/presentation/create_tracker_event.dart';
import 'package:sample_latest/features/daily_tracker/features/events/presentation/cubit/events_cubit.dart';
import 'package:sample_latest/features/daily_tracker/presentation/screens/reminders_actions_checklist.dart';
import 'package:sample_latest/features/daily_tracker/presentation/screens/selected_event.dart';
import 'package:sample_latest/core/utils/enums_type_def.dart';

import '../../../../core/device/widgets/adaptive_layout_builder.dart';
import '../../features/events/presentation/widgets/no_events.dart';

class TodayEventsView extends StatefulWidget {
  final List<EventEntity> todayEvents;

  const TodayEventsView(this.todayEvents, {super.key});

  @override
  createState() => _TodayEventsViewState();
}

class _TodayEventsViewState extends State<TodayEventsView>
    with TickerProviderStateMixin, HelperWidget, CustomDialogs {
  late List<EventEntity> _reminders;
  late List<EventEntity> _actions;
  late AnimationController _animationController;
  late Animation<double> _opacityAnimation;
  late Animation<double> _sizeAnimation;
  int selectedIndex = 0;
  late TabController _tabController;
  final ValueNotifier<int> _tabChangeNotifier = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    LogData.print('## Today events lengths ${widget.todayEvents.length}');

    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          selectedIndex = 0;
        });
        _tabChangeNotifier.value = _tabController.index;
      }
    });

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _sizeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _updateEvents();
    _animationController.forward();
  }

  @override
  void didUpdateWidget(TodayEventsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    LogData.print('## did update widget - Today events lengths  ${widget.todayEvents.length}');

    if (widget.todayEvents != oldWidget.todayEvents) {
      _updateEvents();
      // Reset and forward animation if you want to animate changes
      _animationController.reset();
      _animationController.forward();
    }
  }

  void _updateEvents() {
    _reminders = widget.todayEvents
        .where((e) => e.eventType != EventDayType.action.name)
        .toList();
    _actions = widget.todayEvents
        .where((e) => e.eventType == EventDayType.action.name)
        .toList();

    // Ensure selectedIndex is not out of bounds
    if (_tabController.index == 0 && selectedIndex >= _reminders.length) {
      selectedIndex = _reminders.isNotEmpty ? _reminders.length - 1 : 0;
    } else if (_tabController.index == 1 && selectedIndex >= _actions.length) {
      selectedIndex = _actions.isNotEmpty ? _actions.length - 1 : 0;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    _tabChangeNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveLayoutBuilder(
      builder: (context, deviceType) => Row(
          children: [
            Expanded(
              flex: 5,
              child: Column(
                children: [
                  Padding(
                    padding: DeviceConfiguration.getResponsivePadding(base: 8.0),
                    child: const ResponsiveTitle('Today Events', fontWeight: FontWeight.bold, baseFontSize: 14,),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        TabBar(
                          controller: _tabController,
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
                            controller: _tabController,
                            children: [
                              ActionsChecklistView(
                                  key: const Key('reminders'),
                                  _reminders,
                                  onSelectionOfEvent),
                              ActionsChecklistView(
                                  key: const Key('actions'),
                                  _actions,
                                  onSelectionOfEvent),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (widget.todayEvents.isNotEmpty)
              Expanded(
                flex: 7,
                child: ValueListenableBuilder<int>(
                  valueListenable: _tabChangeNotifier,
                  builder: (context, tabIndex, child) {
                    final bool hasEvents = isNotEmpty(tabIndex);
                    return FadeTransition(
                      opacity: _opacityAnimation,
                      child: SizeTransition(
                        sizeFactor: _sizeAnimation,
                        axisAlignment: 0.0,
                        child: hasEvents
                            ? SelectedEventView(
                                key: UniqueKey(),
                                tabIndex == 0
                                    ? _reminders[selectedIndex]
                                    : _actions[selectedIndex],
                                onDeleteOrEditOrComplete)
                            : const NoEventsToDisplay(),
                      ),
                    );
                  },
                ),
              )
          ],
        ),
    );
  }

  bool isNotEmpty(int index) {
    return index == 0
        ? _reminders.isNotEmpty && selectedIndex < _reminders.length
        : _actions.isNotEmpty && selectedIndex < _actions.length;
  }

  void onDeleteOrEditOrComplete(EventActionType actionType) {
    var events = _tabController.index == 0 ? _reminders : _actions;
    if (selectedIndex >= events.length) return;

    var eventToUpdate = events[selectedIndex];

    switch (actionType) {
      case EventActionType.edit:
        adaptiveDialog(
            context,
            CreateDailyTrackerEvent(context,
                event: eventToUpdate));
        break;
      case EventActionType.completed:
        eventToUpdate
          ..status = EventStatus.completed.name
          ..endDateTime = DateTime.now().millisecondsSinceEpoch;
        context.read<EventsCubit>().updateTodayEventDetails(eventToUpdate);
        break;
      case EventActionType.skip:
        eventToUpdate.status = EventStatus.skip.name;
        context.read<EventsCubit>().updateTodayEventDetails(eventToUpdate);
        break;
      case EventActionType.inProgress:
        eventToUpdate
          ..status = EventStatus.inProgress.name
          ..startDateTime = DateTime.now().millisecondsSinceEpoch;
        context.read<EventsCubit>().updateTodayEventDetails(eventToUpdate);
        break;
    }
    setState(() {

    });
  }

  void onSelectionOfEvent(int index) {
    setState(() {
      selectedIndex = index;
    });
  }
}
