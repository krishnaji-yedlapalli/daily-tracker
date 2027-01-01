import 'package:ui_kit/exception.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/mixins/dialogs.dart';
import 'package:ui_kit/mixins/loaders.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';

import 'widgets/create_tracker_event.dart';
import 'widgets/profile_event_tile.dart';
import 'cubit/profile_events_cubit.dart';
import '../../../shared/params/create_or_update_event_input.dart';

class ProfileEventsView extends StatefulWidget {
  final BuildContext parentContext;

  const ProfileEventsView(this.parentContext, {super.key});

  @override
  State<ProfileEventsView> createState() => _ProfileEventsViewState();
}

class _ProfileEventsViewState extends State<ProfileEventsView>
    with Loaders, CustomDialogs {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetIt.instance.get<ProfileEventsCubit>()
        ..loadEventsBasedOnTheProfile(),
      child: BlocBuilder<ProfileEventsCubit, ProfileEventsState>(
          builder: (context, ProfileEventsState trackState) {
        if (trackState is ExistingEventsStateLoading) {
          return circularLoader();
        }
        if (trackState is ExistingEventsStateFailed) {
          return ExceptionView(trackState.failure,
              onRetry: () => context
                  .read<ProfileEventsCubit>()
                  .loadEventsBasedOnTheProfile());
        }
        if (trackState is ExistingEventsStateLoaded) {
          return _buildEvents(context, trackState.events);
        }
        return const SizedBox.shrink();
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
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text('No events found.'),
      );
    }
    return SizedBox(
      width: double.maxFinite,
      child: ReorderableListView.builder(
        itemCount: events.length,
        shrinkWrap: true,
        itemBuilder: (context, index) {
          final event = events.elementAt(index);
          return ProfileEventTile(
            key: ValueKey(event.id),
            event: event,
            onEdit: onEdit,
            onDelete: (event) => onDelete(context, event),
          );
        },
        onReorder: (oldIndex, newIndex) => context
            .read<ProfileEventsCubit>()
            .reorderEvents(oldIndex, newIndex),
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

  void onCreateOrUpdateEvent(
      BuildContext context, CreateOrUpdateEventInput input) async {
    context.read<ProfileEventsCubit>().createOrUpdateEvent(input);
  }
}
