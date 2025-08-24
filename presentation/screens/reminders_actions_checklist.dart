import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample_latest/core/mixins/date_formats.dart';
import 'package:sample_latest/core/mixins/dialogs.dart';
import 'package:sample_latest/core/mixins/helper_widgets_mixin.dart';
import 'package:sample_latest/features/daily_tracker/features/events/presentation/create_tracker_event.dart';
import 'package:sample_latest/core/utils/enums_type_def.dart';
import 'package:sample_latest/features/daily_tracker/features/events/presentation/cubit/today_events_cubit.dart';
import 'package:sample_latest/features/daily_tracker/presentation/widgets/event_list_item.dart';

import '../../domain/entities/event_entity.dart';

class ActionsChecklistView extends StatefulWidget {
  final List<EventEntity> todayEvents;
  final ValueChanged<int> callBack;

  const ActionsChecklistView(this.todayEvents, this.callBack, {super.key});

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
    _items.addAll(widget.todayEvents);
  }

  @override
  void didUpdateWidget(ActionsChecklistView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.todayEvents != widget.todayEvents) {
      _syncItems();
    }
  }

  void _syncItems() {
    var newItems = widget.todayEvents;
    var oldItems = List<EventEntity>.from(_items);

    // Remove items
    for (int i = oldItems.length - 1; i >= 0; i--) {
      if (!newItems.any((item) => item.id == oldItems[i].id)) {
        var removedItem = _items.removeAt(i);
        _listKey.currentState?.removeItem(
          i,
          (context, animation) =>
              _buildItem(context, removedItem, animation),
        );
      }
    }

    // Add and update items
    for (int i = 0; i < newItems.length; i++) {
      var newItem = newItems[i];
      int oldIndex = oldItems.indexWhere((item) => item.id == newItem.id);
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
    var size = MediaQuery.of(context).size;
    return SizedBox(
      height: size.height - 200,
      width: size.width - 100,
      child: widget.todayEvents.isEmpty
          ? emptyMessage('No Events')
          : AnimatedList(
              key: _listKey,
              initialItemCount: _items.length,
              itemBuilder: (context, index, animation) {
                return _buildItem(context, _items[index], animation);
              },
            ),
    );
  }

  Widget _buildItem(
      BuildContext context, EventEntity event, Animation<double> animation) {
    int index = _items.indexOf(event);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: FadeTransition(
        opacity: animation,
        child: SizeTransition(
          sizeFactor: animation,
          axisAlignment: 0.0,
          child: Material(
            color: Colors.white.withOpacity(0.8),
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
