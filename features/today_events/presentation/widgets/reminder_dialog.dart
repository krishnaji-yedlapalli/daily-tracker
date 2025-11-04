import 'package:flutter/material.dart';
import '../../../../../../../shared/mixins/dialogs.dart';
import 'package:sample_latest/features/daily_tracker/data/model/action_event.dart';

class ReminderDialog extends StatelessWidget with CustomDialogs {
  final List<ActionEventModel> actions;

  const ReminderDialog({super.key, required this.actions});

  @override
  Widget build(BuildContext context) {
    return dialogWithButtons(
      title: 'Reminders',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: actions
            .map((action) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Text('• ${action.label}',
                      style: Theme.of(context).textTheme.titleSmall),
                ))
            .toList(),
      ),
      actions: ['Done'],
      callBack: (index) {
        Navigator.of(context).pop();
      },
    );
  }
}
