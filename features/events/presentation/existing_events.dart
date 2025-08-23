import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sample_latest/core/mixins/dialogs.dart';
import 'package:sample_latest/core/mixins/loaders.dart';
import 'package:sample_latest/features/daily_tracker/domain/entities/event_entity.dart';
import 'package:sample_latest/features/daily_tracker/features/events/presentation/create_tracker_event.dart';
import 'package:sample_latest/features/daily_tracker/features/events/presentation/cubit/events_cubit.dart';

class ExistingEventsView extends StatefulWidget {
  final BuildContext parentContext;

  const ExistingEventsView(this.parentContext, {super.key});

  @override
  State<ExistingEventsView> createState() => _ExistingEventsViewState();
}

class _ExistingEventsViewState extends State<ExistingEventsView>
    with Loaders, CustomDialogs {
  final List<EventEntity> _events = [];

  @override
  void initState() {
    super.initState();
    // Load events once when the widget is initialized.
    widget.parentContext.read<EventsCubit>().loadEventsBasedOnTheUser();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: widget.parentContext.read<EventsCubit>(),
      child: BlocListener<EventsCubit, EventsState>(
        listener: (context, state) {
          if (state is EventsStateLoaded) {
            setState(() {
              // Update local list when bloc state changes
              _events.clear();
              _events.addAll(state.events);
            });
          }
        },
        child: BlocBuilder<EventsCubit, EventsState>(
            builder: (context, EventsState trackState) {
          if (trackState is EventsStateLoading) {
            return circularLoader();
          }
          return _buildEvents(context, _events);
        }),
      ),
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
            var event = events[index];
            return ListTile(
              key: ValueKey(event.id),
              title: Text(event.title),
              subtitle: Text(event.description),
              isThreeLine: true,
              trailing: Wrap(
                children: [
                  IconButton(
                      icon: const Icon(Icons.edit), onPressed: () => onEdit(event)),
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
            context.read<EventsCubit>().updateEventsOrder(events);
          },
        ),
    );
  }

  void onClose(BuildContext context, int index) {
    if (index == 0) {
      GoRouter.of(context).pop();
    } else if (index == 1) {
      adaptiveDialog(context, CreateDailyTrackerEvent(widget.parentContext));
    }
  }

  void onDelete(BuildContext context, EventEntity event) {
    context.read<EventsCubit>().deleteEvent(event);
  }

  void onEdit(EventEntity event) {
    adaptiveDialog(widget.parentContext,
        CreateDailyTrackerEvent(widget.parentContext, event: event));
  }
}
