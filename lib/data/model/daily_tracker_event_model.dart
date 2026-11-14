import 'package:daily_tracker_feature/data/model/action_event.dart';
import 'package:app_core/core/utils/enums_type_def.dart';

import '../../domain/entities/event_entity.dart';

class DailyTrackerEventModel {
  DailyTrackerEventModel(
    this.id,
    this.eventType,
    this.title,
    this.description,
    this.selectedDateTime, {
    this.actionCheckList = const [],
    this.startDateTime,
    this.endDateTime,
    this.cutOffTime,
    this.warningMessage,
    this.rank,
    this.status = 'pending',
  });

  final String id;
  final String eventType;
  final String title;
  final String description;
  final DateTime selectedDateTime;
  final List<ActionEventModel> actionCheckList;
  DateTime? startDateTime;
  DateTime? endDateTime;
  DateTime? cutOffTime;
  String? warningMessage;
  int? rank;
  String status;

  /// Converts ISO-8601 API date strings into [DateTime]. Integer timestamps
  /// are retained for backwards compatibility.
  factory DailyTrackerEventModel.fromJson(Map<String, dynamic> json) {
    final checklist = json['actionList'];

    return DailyTrackerEventModel(
      json['id'] as String? ?? '',
      (json['eventType'] as String? ?? '').toLowerCase(),
      json['title'] as String? ?? '',
      json['description'] as String? ?? '',
      _toDateTime(json['selectedDateTime'])!,
      actionCheckList: (checklist as List<dynamic>? ?? [])
          .map(
              (item) => ActionEventModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      startDateTime: _toDateTime(json['startDateTime']),
      endDateTime: _toDateTime(json['endDateTime']),
      cutOffTime: _toDateTime(json['cutOffTime']),
      warningMessage: json['warningMessage'] as String?,
      rank: (json['rank'] as num?)?.toInt(),
      status: _normaliseStatus(json['status'] as String? ?? 'pending'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eventType': eventType,
      'title': title,
      'description': description,
      'selectedDateTime': selectedDateTime,
      'actionList': actionCheckList.map((action) => action.toJson()).toList(),
      'startDateTime': startDateTime,
      'endDateTime': endDateTime,
      'cutOffTime': cutOffTime,
      'warningMessage': warningMessage,
      'rank': rank,
      'status': status,
    };
  }

  EventEntity toEntity() {
    return EventEntity(
      id: id,
      eventType: eventType,
      title: title,
      description: description,
      selectedDateTime: selectedDateTime,
      actionCheckList: actionCheckList,
      startDateTime: startDateTime,
      endDateTime: endDateTime,
      cutOffTime: cutOffTime,
      warningMessage: warningMessage,
      status: status,
      rank: rank,
    );
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value is String && value.isNotEmpty) {
      // Append 'Z' only if the string doesn't already carry a timezone suffix,
      // so both "2026-11-11T12:32:00" and "2026-11-11T12:32:00.000Z" are
      // treated as UTC and converted to local time.
      final normalised =
          value.endsWith('Z') || value.contains('+') ? value : '${value}Z';
      return DateTime.parse(normalised).toLocal();
    }
    return null;
  }

  static String _normaliseStatus(String value) {
    switch (value.trim().toLowerCase().replaceAll(RegExp(r'[^a-z]'), '')) {
      case 'inprogress':
        return EventStatus.inProgress.name;
      case 'completed':
        return EventStatus.completed.name;
      case 'skip':
      case 'skipped':
        return EventStatus.skip.name;
      case 'pending':
      default:
        return EventStatus.pending.name;
    }
  }
}
