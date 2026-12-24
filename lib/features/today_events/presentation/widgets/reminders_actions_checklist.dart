import 'package:flutter/material.dart';
import 'package:app_core/core/mixins/date_formats.dart';
import 'package:app_core/core/utils/enums_type_def.dart';
import 'package:ui_kit/mixins/dialogs.dart';
import 'package:ui_kit/mixins/helper_widgets_mixin.dart';
import 'package:daily_tracker_feature/features/today_events/presentation/widgets/event_list_item.dart';

import '../../../../domain/entities/event_entity.dart';

class ActionsChecklistView extends StatefulWidget {
  final List<EventEntity> todayEvents;
  final ValueChanged<int> callBack;
  final bool groupFinished;
  final int selectedEventIndex;

  const ActionsChecklistView(this.todayEvents, this.callBack,
      {super.key, this.groupFinished = false, this.selectedEventIndex = 0});

  @override
  State<ActionsChecklistView> createState() => _ActionsChecklistViewState();
}

class _ActionsChecklistViewState extends State<ActionsChecklistView>
    with
        SingleTickerProviderStateMixin,
        HelperWidget,
        CustomDialogs,
        DateFormats,
        AutomaticKeepAliveClientMixin<ActionsChecklistView> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  final List<EventEntity> _items = [];
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    if (!widget.groupFinished) _items.addAll(widget.todayEvents);
  }

  @override
  void didUpdateWidget(ActionsChecklistView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.groupFinished && oldWidget.todayEvents != widget.todayEvents) {
      _syncItems();
    }
  }

  void _syncItems() {
    final newItems = widget.todayEvents;
    final oldItems = List<EventEntity>.from(_items);

    // Remove items
    for (int i = oldItems.length - 1; i >= 0; i--) {
      if (!newItems.any((item) => item.id == oldItems[i].id)) {
        final removedItem = _items.removeAt(i);
        _listKey.currentState?.removeItem(
          i,
          (context, animation) => _buildItem(context, removedItem, animation),
        );
      }
    }

    // Add and update items
    for (int i = 0; i < newItems.length; i++) {
      final newItem = newItems[i];
      final int oldIndex = oldItems.indexWhere((item) => item.id == newItem.id);
      if (oldIndex == -1) {
        _items.insert(i, newItem);
        _listKey.currentState?.insertItem(i);
      } else {
        // If item exists, update it.
        _items[i] = newItem;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (widget.groupFinished) return _buildGroupedReminders(context);
    return widget.todayEvents.isEmpty
        ? emptyMessage('No Events')
        : AnimatedList(
            key: _listKey,
            initialItemCount: _items.length,
            itemBuilder: (context, index, animation) {
              return _buildItem(context, _items[index], animation);
            },
          );
  }

  Widget _buildGroupedReminders(BuildContext context) {
    if (widget.todayEvents.isEmpty) return emptyMessage('No Events');

    final active = <int>[];
    final finished = <int>[];
    for (var index = 0; index < widget.todayEvents.length; index++) {
      final status = widget.todayEvents[index].status;
      if (status == EventStatus.completed.name ||
          status == EventStatus.skip.name) {
        finished.add(index);
      } else {
        active.add(index);
      }
    }

    return ListView(
      children: [
        for (final index in active) _buildGroupedItem(index),
        if (finished.isNotEmpty) ...[
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text('Completed & Skipped',
                style: Theme.of(context).textTheme.titleSmall),
          ),
          for (final index in finished) _buildGroupedItem(index),
        ],
      ],
    );
  }

  Widget _buildGroupedItem(int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: Colors.white.withValues(alpha: 0.8),
        child: EventListItem(
          event: widget.todayEvents[index],
          isSelected: widget.selectedEventIndex == index,
          onTap: () => widget.callBack(index),
        ),
      ),
    );
  }

  Widget _buildItem(
      BuildContext context, EventEntity event, Animation<double> animation) {
    final int index = _items.indexOf(event);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: FadeTransition(
        opacity: animation,
        child: SizeTransition(
          sizeFactor: animation,
          axisAlignment: 0.0,
          child: Material(
            color: Colors.white.withValues(alpha: 0.8),
            child: EventListItem(
              event: event,
              isSelected: selectedIndex == index,
              onTap: () => onSelectionOfEvent(index),
            ),
          ),
        ),
      ),
    );
  }

  // void onDeleteOrEditOrComplete(EventActionType actionType) {
  //   if (selectedIndex < 0 || selectedIndex >= _items.length) return;
  //
  //   var eventToUpdate = _items[selectedIndex];
  //
  //   switch (actionType) {
  //     case EventActionType.edit:
  //       adaptiveDialog(context,
  //           CreateDailyTrackerEvent(context, event: eventToUpdate));
  //       break;
  //     case EventActionType.completed:
  //       eventToUpdate
  //         ..status = EventStatus.completed.name
  //         ..endDateTime = DateTime.now().millisecondsSinceEpoch;
  //       context.read<EventsCubit>().updateTodayEventDetails(eventToUpdate);
  //       break;
  //     case EventActionType.skip:
  //       eventToUpdate.status = EventStatus.skip.name;
  //       context.read<EventsCubit>().updateTodayEventDetails(eventToUpdate);
  //       break;
  //     case EventActionType.inProgress:
  //       eventToUpdate
  //         ..status = EventStatus.inProgress.name
  //         ..startDateTime = DateTime.now().millisecondsSinceEpoch;
  //       context.read<EventsCubit>().updateTodayEventDetails(eventToUpdate);
  //       break;
  //   }
  //   setState(() {});
  // }

  void onSelectionOfEvent(int index) {
    setState(() {
      selectedIndex = index;
    });
    widget.callBack(index);
  }

  @override
  bool get wantKeepAlive => true;
}
