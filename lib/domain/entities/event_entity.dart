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
