import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample_latest/core/mixins/loaders.dart';
import 'package:sample_latest/features/daily_tracker/domain/entities/event_entity.dart';
import 'package:sample_latest/features/daily_tracker/features/today_events/presentation/widgets/today_events.dart';

import 'cubit/today_events_cubit.dart';

class TodayEventsPage extends StatelessWidget with Loaders {
  const TodayEventsPage(this.todayEvents, {super.key});

  final List<EventEntity> todayEvents;

  @override
  Widget build(BuildContext context) {
    context.read<TodayEventsCubit>().loadTodayEvents(todayEvents);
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
