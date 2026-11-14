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

  /// Epoch milliseconds for the cut-off time. Null when not set.
  final int? cutOffTime;

  /// Optional message spoken aloud when the cut-off time is crossed.
  final String? warningMessage;

  const CreateOrUpdateEventInput({
    this.eventId,
    required this.eventType,
    required this.title,
    required this.description,
    required this.selectedDateTime,
    required this.actionCheckList,
    this.cutOffTime,
    this.warningMessage,
  });
}
