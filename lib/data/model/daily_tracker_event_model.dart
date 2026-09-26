import 'package:daily_tracker_feature/data/model/action_event.dart';
import 'package:app_core/core/utils/enums_type_def.dart';

import '../../domain/entities/event_entity.dart';

class DailyTrackerEventModel {
  DailyTrackerEventModel(this.id, this.eventType, this.title, this.description,
      this.createdDate, this.selectedDateTime,
      {this.actionCheckList = const [],
      this.updatedDate,
      this.startDateTime,
      this.endDateTime,
      this.rank,
      this.status = 'pending'});

  final String id;

  final String eventType;

  final String title;

  final String description;

  final int createdDate;

  final int? updatedDate;

  final int selectedDateTime;

  final List<ActionEventModel> actionCheckList;

  int? startDateTime;

  int? endDateTime;

  int? rank;

  String status;

  /// Converts ISO-8601 API date strings into epoch milliseconds used by the
  /// domain layer. Integer timestamps are retained for backwards compatibility.
  factory DailyTrackerEventModel.fromJson(Map<String, dynamic> json) {
    final checklist = json['actionCheckList'] ?? json['actionChecklist'];

    return DailyTrackerEventModel(
      json['id'] as String? ?? '',
      json['eventType'] as String? ?? '',
      json['title'] as String? ?? '',
      json['description'] as String? ?? '',
      _toEpochMilliseconds(json['createdDate']) ?? 0,
      _toEpochMilliseconds(json['selectedDateTime']) ?? 0,
      actionCheckList: (checklist as List<dynamic>? ?? [])
          .map(
              (item) => ActionEventModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      updatedDate: _toEpochMilliseconds(json['updatedDate']),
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
      'createdDate': createdDate,
      'updatedDate': updatedDate,
      'selectedDateTime': selectedDateTime,
      'actionCheckList':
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
        createdDate: createdDate,
        updatedDate: updatedDate,
        selectedDateTime: selectedDateTime,
        actionCheckList: actionCheckList,
        startDateTime: startDateTime,
        endDateTime: endDateTime,
        status: status,
        rank: rank);
  }

  static int? _toEpochMilliseconds(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String && value.isNotEmpty) {
      return DateTime.parse(value).millisecondsSinceEpoch;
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
