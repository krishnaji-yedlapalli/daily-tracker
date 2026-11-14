import 'package:daily_tracker_feature/data/model/action_event.dart';

class EventEntity {
  final String? id;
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

  EventEntity({
    required this.id,
    required this.eventType,
    required this.title,
    required this.description,
    required this.selectedDateTime,
    required this.actionCheckList,
    this.startDateTime,
    this.endDateTime,
    this.cutOffTime,
    this.warningMessage,
    this.rank,
    this.status = 'pending',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eventType': eventType,
      'title': title,
      'description': description,
      'selectedDateTime': selectedDateTime,
      'actionList': actionCheckList.map((e) => e.toJson()).toList(),
      'startDateTime': startDateTime,
      'endDateTime': endDateTime,
      'cutOffTime': cutOffTime?.millisecondsSinceEpoch,
      'warningMessage': warningMessage,
      'rank': rank,
      'status': status,
    };
  }

  factory EventEntity.fromJson(Map<String, dynamic> json) {
    return EventEntity(
      id: json['id'] as String?,
      eventType: (json['eventType'] as String).toLowerCase(),
      title: json['title'] as String,
      description: json['description'] as String,
      selectedDateTime: DateTime.parse(json['selectedDateTime']),
      actionCheckList: ((json['actionList'] ?? []) as List<dynamic>)
          .map((e) => ActionEventModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      startDateTime: json['startDateTime'] != null
          ? DateTime.parse('${json['startDateTime']}Z').toLocal()
          : null,
      endDateTime: json['endDateTime'] != null
          ? DateTime.parse('${json['endDateTime']}Z').toLocal()
          : null,
      cutOffTime: json['cutOffTime'] != null
          ? DateTime.parse('${json['cutOffTime']}Z').toLocal()
          : null,
      warningMessage: json['warningMessage'] as String?,
      rank: json['rank'] as int?,
      status: json['status'] as String? ?? 'pending',
    );
  }

  EventEntity copyWith({
    String? id,
    String? eventType,
    String? title,
    String? description,
    DateTime? selectedDateTime,
    List<ActionEventModel>? actionCheckList,
    DateTime? startDateTime,
    DateTime? endDateTime,
    DateTime? cutOffTime,
    String? warningMessage,
    int? rank,
    String? status,
  }) {
    return EventEntity(
      id: id ?? this.id,
      eventType: eventType ?? this.eventType,
      title: title ?? this.title,
      description: description ?? this.description,
      selectedDateTime: selectedDateTime ?? this.selectedDateTime,
      actionCheckList: actionCheckList ?? this.actionCheckList,
      startDateTime: startDateTime ?? this.startDateTime,
      endDateTime: endDateTime ?? this.endDateTime,
      cutOffTime: cutOffTime ?? this.cutOffTime,
      warningMessage: warningMessage ?? this.warningMessage,
      rank: rank ?? this.rank,
      status: status ?? this.status,
    );
  }
}
