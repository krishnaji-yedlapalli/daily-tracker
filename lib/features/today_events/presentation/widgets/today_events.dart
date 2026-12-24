import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_core/core/common/logger/debug_log.dart';
import 'package:app_core/core/common/sound_effects_player.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:ui_kit/mixins/dialogs.dart';
import 'package:ui_kit/mixins/helper_widgets_mixin.dart';
import 'package:daily_tracker_feature/features/today_events/presentation/widgets/selected_event.dart';
import 'package:daily_tracker_feature/features/today_events/presentation/widgets/today_events_layout.dart';
import 'package:daily_tracker_feature/features/today_events/presentation/widgets/today_events_list_pane.dart';
import 'package:app_core/core/utils/enums_type_def.dart';

import '../../../profile_events/presentation/widgets/create_tracker_event.dart';
import '../../../profile_events/presentation/widgets/no_events.dart';
import '../cubit/today_events_cubit.dart';

class TodayEventsView extends StatefulWidget {
  final CategorizedEvents todayEvents;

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
  String? _selectedReminderId;
  bool showDetailOnMobile = false;
  late TabController _tabController;
  final ValueNotifier<int> _tabChangeNotifier = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    LogData.print(
        '## Today events lengths ${widget.todayEvents.reminders.length + widget.todayEvents.actions.length}');

    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          selectedIndex = 0;
          _selectedReminderId =
              _tabController.index == 0 && _reminders.isNotEmpty
                  ? _reminders.first.id
                  : null;
          showDetailOnMobile = false;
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
    LogData.print(
        '## did update widget - Today events lengths  ${widget.todayEvents.reminders.length + widget.todayEvents.actions.length}');

    if (widget.todayEvents != oldWidget.todayEvents) {
      _updateEvents();
      _animationController.reset();
      _animationController.forward();
    }
  }

  void _updateEvents() {
    _reminders = widget.todayEvents.reminders;
    _actions = widget.todayEvents.actions;

    if (_tabController.index == 0 && _reminders.isNotEmpty) {
      final selectedReminderIndex = _selectedReminderId == null
          ? -1
          : _reminders.indexWhere((event) => event.id == _selectedReminderId);
      selectedIndex = selectedReminderIndex >= 0
          ? selectedReminderIndex
          : selectedIndex.clamp(0, _reminders.length - 1);
      _selectedReminderId = _reminders[selectedIndex].id;
    } else if (_tabController.index == 1 && selectedIndex >= _actions.length) {
      selectedIndex = _actions.isNotEmpty ? _actions.length - 1 : 0;
    } else if (_tabController.index == 0) {
      selectedIndex = 0;
      _selectedReminderId = null;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    _tabChangeNotifier.dispose();
    super.dispose();
  }

  bool get _hasAnyEvents =>
      widget.todayEvents.reminders.isNotEmpty ||
      widget.todayEvents.actions.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final listPane = TodayEventsListPane(
      tabController: _tabController,
      reminders: _reminders,
      actions: _actions,
      selectedReminderIndex: selectedIndex,
      onSelectionOfEvent: onSelectionOfEvent,
    );

    return TodayEventsLayout(
      listPane: listPane,
      detailPane: ValueListenableBuilder<int>(
        valueListenable: _tabChangeNotifier,
        builder: (context, tabIndex, child) => _buildDetailPane(tabIndex),
      ),
      hasAnyEvents: _hasAnyEvents,
      showDetailOnMobile: showDetailOnMobile,
      onMobileBack: onMobileBack,
      opacityAnimation: _opacityAnimation,
      sizeAnimation: _sizeAnimation,
    );
  }

  Widget _buildDetailPane(int tabIndex) {
    if (!_isSelectionValid(tabIndex)) {
      return const NoEventsToDisplay();
    }

    final event =
        tabIndex == 0 ? _reminders[selectedIndex] : _actions[selectedIndex];

    return SelectedEventView(
      key: ValueKey(event.id ?? '${tabIndex}_$selectedIndex'),
      event,
      onDeleteOrEditOrComplete,
    );
  }

  bool _isSelectionValid(int index) {
    return index == 0
        ? _reminders.isNotEmpty && selectedIndex < _reminders.length
        : _actions.isNotEmpty && selectedIndex < _actions.length;
  }

  void onDeleteOrEditOrComplete(EventActionType actionType) {
    final events = _tabController.index == 0 ? _reminders : _actions;
    if (selectedIndex >= events.length) return;

    final eventToUpdate = events[selectedIndex];

    if (actionType == EventActionType.inProgress) {
      unawaited(
        SoundEffectsPlayer.play('asset/sound_effects/start.mp3'),
      );
    } else if (actionType == EventActionType.completed) {
      unawaited(
        SoundEffectsPlayer.play('asset/sound_effects/complete_sound.mp3'),
      );
    } else if (actionType == EventActionType.skip) {
      unawaited(
        SoundEffectsPlayer.play('asset/sound_effects/skip_sound.mp3'),
      );
    }

    if (actionType == EventActionType.edit) {
      adaptiveDialog(
          context, CreateOrUpdatedProfileEvent(event: eventToUpdate));
    } else {
      context
          .read<TodayEventsCubit>()
          .onPerformAction(actionType, eventToUpdate);
    }

    setState(() {});
  }

  void onSelectionOfEvent(int index) {
    setState(() {
      selectedIndex = index;
      if (_tabController.index == 0 && index < _reminders.length) {
        _selectedReminderId = _reminders[index].id;
      }
      showDetailOnMobile = true;
    });
    _animationController.reset();
    _animationController.forward();
  }

  void onMobileBack() {
    setState(() {
      showDetailOnMobile = false;
    });
  }
}
