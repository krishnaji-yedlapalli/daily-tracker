import 'package:daily_tracker_feature/data/model/action_event.dart';

/// Editable values submitted by the create or update event form.
///
/// System-managed fields such as timestamps, rank, and status are assigned or
/// retained by the use case.
class CreateOrUpdateEventInput {
  final String? eventId;
  final String eventType;
  final String title;
  final String description;
  final int selectedDateTime;
  final List<ActionEventModel> actionCheckList;

  const CreateOrUpdateEventInput({
    this.eventId,
    required this.eventType,
    required this.title,
    required this.description,
    required this.selectedDateTime,
    required this.actionCheckList,
  });
}
