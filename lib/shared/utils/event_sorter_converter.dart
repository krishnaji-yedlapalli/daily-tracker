import 'package:app_core/core/mixins/date_formats.dart';
import 'package:app_core/core/mixins/helper_methods.dart';
import 'package:app_core/core/utils/enums_type_def.dart';
import 'package:flutter/foundation.dart';
import '../../domain/entities/event_entity.dart';

class EventSortHelper with HelperMethods, DateFormats {
  List<EventEntity> getTodaySortedEvent(
    List<EventEntity> events,
  ) {
    final todayEvents = <EventEntity>[];

    try {
      if (events.isNotEmpty) {
        for (var event in events) {
          final EventDayType eventType = HelperMethods.enumFromString(
                  EventDayType.values, event.eventType) ??
              EventDayType.everyday;
          final selectedDateTime =
              DateTime.fromMillisecondsSinceEpoch(event.selectedDateTime);

          switch (eventType) {
            case EventDayType.everyday:
              todayEvents.add(event);
            case EventDayType.dayByDay:
              final days =
                  daysBetweenTwoDates(selectedDateTime, DateTime.now());
              if (days.isEven) {
                todayEvents.add(event);
              }
            case EventDayType.weekly:
              if (selectedDateTime.weekday == DateTime.now().weekday) {
                todayEvents.add(event);
              }
            case EventDayType.fortnight:
            case EventDayType.quaterly:
            case EventDayType.customDate:
              if (compareDatesWithoutTime(selectedDateTime, DateTime.now())) {
                todayEvents.add(event);
              }
            case EventDayType.action:
              todayEvents.add(event);
            case EventDayType.monthly:
              if (selectedDateTime.day == DateTime.now().day) {
                todayEvents.add(event);
              }
          }
        }
      }
    } catch (e) {
      debugPrint(e.toString());
    }

    todayEvents.sort((a, b) {
      final aRank = a.rank ?? 999999;
      final bRank = b.rank ?? 999999;
      return aRank.compareTo(bRank);
    });

    todayEvents.sort((a, b) {
      final aIndex =
          EventStatus.values.indexWhere((status) => status.name == a.status);
      final bIndex =
          EventStatus.values.indexWhere((status) => status.name == b.status);

      if (aIndex != bIndex) {
        return aIndex.compareTo(bIndex);
      }

      // If both are 'completed', sort by endDateTime in ascending order.
      if (a.status == EventStatus.completed.name) {
        final aDate = a.endDateTime ?? 0;
        final bDate = b.endDateTime ?? 0;
        return aDate.compareTo(bDate);
      }

      return 0;
    });

    return todayEvents;
  }
}
