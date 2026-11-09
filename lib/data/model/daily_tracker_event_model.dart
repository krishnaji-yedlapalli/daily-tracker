import 'package:daily_tracker_feature/data/model/action_event.dart';
import 'package:app_core/core/utils/enums_type_def.dart';

import '../../domain/entities/event_entity.dart';

class DailyTrackerEventModel {
  DailyTrackerEventModel(this.id, this.eventType, this.title, this.description,
       this.selectedDateTime,
      {this.actionCheckList = const [],
      this.startDateTime,
      this.endDateTime,
      this.rank,
      this.status = 'pending'});

  final String id;

  final String eventType;

  final String title;

  final String description;


  final DateTime selectedDateTime;

  final List<ActionEventModel> actionCheckList;

  DateTime? startDateTime;

  DateTime? endDateTime;

  int? rank;

  String status;

  /// Converts ISO-8601 API date strings into epoch milliseconds used by the
  /// domain layer. Integer timestamps are retained for backwards compatibility.
  factory DailyTrackerEventModel.fromJson(Map<String, dynamic> json) {
    final checklist = json['actionList'] ?? json['actionList'];

    return DailyTrackerEventModel(
      json['id'] as String? ?? '',
      (json['eventType'] as String? ?? '').toLowerCase(),
      json['title'] as String? ?? '',
      json['description'] as String? ?? '',
      _toEpochMilliseconds(json['selectedDateTime'])!,
      actionCheckList: (checklist as List<dynamic>? ?? [])
          .map(
              (item) => ActionEventModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      startDateTime: _toEpochMilliseconds(json['startDateTime']),
      endDateTime: _toEpochMilliseconds(json['endDateTime']),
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
      'actionList':
          actionCheckList.map((action) => action.toJson()).toList(),
      'startDateTime': startDateTime,
      'endDateTime': endDateTime,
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
        status: status,
        rank: rank);
  }

  static DateTime? _toEpochMilliseconds(String? value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.parse('${value}Z').toLocal();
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
