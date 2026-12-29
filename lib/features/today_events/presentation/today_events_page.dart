import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/mixins/loaders.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/features/today_events/presentation/widgets/today_events.dart';

import 'cubit/today_events_cubit.dart';

/// Shows today's events and runs cut-off announcements while it is on screen.
///
/// Each time this page is created (a new dashboard visit) announcements start
/// fresh, and they stop when it is removed. Rebuilds never restart them.
class TodayEventsPage extends StatefulWidget {
  const TodayEventsPage(this.todayEvents, {super.key});

  final List<EventEntity> todayEvents;

  @override
  State<TodayEventsPage> createState() => _TodayEventsPageState();
}

class _TodayEventsPageState extends State<TodayEventsPage> with Loaders {
  late final TodayEventsCubit _cubit;
  late final int _monitoringToken;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<TodayEventsCubit>();
    _cubit.loadTodayEvents(widget.todayEvents);
    _monitoringToken = _cubit.startCutOffMonitoring();
  }

  @override
  void didUpdateWidget(covariant TodayEventsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.todayEvents, widget.todayEvents)) {
      // New list for the same visit: refresh the list, keep what was announced.
      _cubit.loadTodayEvents(widget.todayEvents);
    }
  }

  @override
  void dispose() {
    _cubit.stopCutOffMonitoring(_monitoringToken);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodayEventsCubit, TodayEventsState>(
        builder: (context, state) {
      if (state is TodayEventsStateLoaded) {
        return TodayEventsView(state.categorizedEvents);
      } else {
        return circularLoader();
      }
    });
  }
}
