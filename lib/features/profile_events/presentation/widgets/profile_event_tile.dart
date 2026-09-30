import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:flutter/material.dart';

/// A reusable row for displaying a profile event with edit and delete actions.
class ProfileEventTile extends StatelessWidget {
  final EventEntity event;
  final ValueChanged<EventEntity> onEdit;
  final ValueChanged<EventEntity> onDelete;

  const ProfileEventTile({
    required this.event,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(event.title),
      subtitle: Text(event.description),
      isThreeLine: true,
      trailing: Wrap(
        children: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => onEdit(event),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => onDelete(event),
          ),
        ],
      ),
    );
  }
}
