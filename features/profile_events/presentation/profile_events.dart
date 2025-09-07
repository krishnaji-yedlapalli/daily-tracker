import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:sample_latest/core/mixins/dialogs.dart';
import 'package:sample_latest/core/mixins/loaders.dart';
import 'package:sample_latest/features/daily_tracker/domain/entities/event_entity.dart';

import '../../today_events/presentation/cubit/today_events_cubit.dart';
import 'widgets/create_tracker_event.dart';
import 'cubit/profile_events_cubit.dart';

class ProfileEventsView extends StatefulWidget {
  final BuildContext parentContext;

  const ProfileEventsView(this.parentContext, {super.key});

  @override
  State<ProfileEventsView> createState() => _ProfileEventsViewState();
}

class _ProfileEventsViewState extends State<ProfileEventsView>
    with Loaders, CustomDialogs {
  final List<EventEntity> _events = [];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetIt.instance.get<ProfileEventsCubit>()
        ..loadEventsBasedOnTheProfile(),
      child: BlocConsumer<ProfileEventsCubit, ProfileEventsState>(
          listener: (context, state) {
        if (state is ExistingEventsStateLoaded) {
          setState(() {
            // Update local list when bloc state changes
            _events.clear();
            _events.addAll(state.events);
          });
        }
      }, builder: (context, ProfileEventsState trackState) {
        if (trackState is ExistingEventsStateLoading) {
          return circularLoader();
        }
        return _buildEvents(context, _events);
      }),
    );
  }

  Widget _buildEvents(BuildContext context, List<EventEntity> events) {
    return dialogWithButtons(
        title: 'Existing Events',
        content: _buildList(context, events),
        actions: ['Close', 'Create Event'],
        callBack: (index) => onClose(context, index));
  }

  Widget _buildList(BuildContext context, List<EventEntity> events) {
    if (events.isEmpty) {
      return const Center(child: Text('No events found.'));
    }
    return SizedBox(
      width: double.maxFinite,
      child: ReorderableListView.builder(
        itemCount: events.length,
        shrinkWrap: true,
        itemBuilder: (context, index) {
          final event = events[index];
          return ListTile(
            key: ValueKey(event.id),
            title: Text(event.title),
            subtitle: Text(event.description),
            isThreeLine: true,
            trailing: Wrap(
              children: [
                IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => onEdit(event)),
                IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => onDelete(context, event)),
              ],
            ),
          );
        },
        onReorder: (int oldIndex, int newIndex) {
          setState(() {
            if (newIndex > oldIndex) {
              newIndex -= 1;
            }
            final EventEntity item = events.removeAt(oldIndex);
            events.insert(newIndex, item);
          });
          // Persist the new order
          context.read<ProfileEventsCubit>().updateEventsOrder(events);
        },
      ),
    );
  }

  void onClose(BuildContext context, int index) {
    if (index == 0) {
      GoRouter.of(context).pop();
    } else if (index == 1) {
      adaptiveDialog(
          context,
          CreateOrUpdatedProfileEvent(
            onCreateOrUpdateEvent: (e) => onCreateOrUpdateEvent(context, e),
          ));
    }
  }

  void onDelete(BuildContext context, EventEntity event) {
    context.read<ProfileEventsCubit>().deleteEvent(event);
  }

  void onEdit(EventEntity event) {
    adaptiveDialog(
        widget.parentContext,
        CreateOrUpdatedProfileEvent(
            event: event,
            onCreateOrUpdateEvent: (e) => onCreateOrUpdateEvent(context, e)));
  }

  void onCreateOrUpdateEvent(BuildContext context, EventEntity event) async {
    final updatedEvent =
        await context.read<ProfileEventsCubit>().createOrUpdateEvent(event);
    if (!mounted) return;
    if (updatedEvent != null) {
      // ignore: use_build_context_synchronously
      final todayTrackerCubit = widget.parentContext.read<TodayEventsCubit>();
      todayTrackerCubit.addNewEvent(updatedEvent);
    }
  }
}
