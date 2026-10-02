import 'package:flutter/material.dart';
import 'package:daily_tracker_feature/data/model/action_event.dart';

class SelectedEventChecklist extends StatelessWidget {
  final List<ActionEventModel> actions;
  final void Function(bool? value, ActionEventModel event) onChanged;

  const SelectedEventChecklist({
    super.key,
    required this.actions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      return Align(
        alignment: Alignment.topLeft,
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.start,
          alignment: WrapAlignment.start,
          runSpacing: 10,
          children: actions
              .map(
                (e) => SizedBox(
                  width: constraints.maxWidth / 2,
                  child: CheckboxListTile(
                    value: e.isSelected,
                    title: Text(e.label),
                    onChanged: (value) => onChanged(value, e),
                  ),
                ),
              )
              .toList(),
        ),
      );
    });
  }
}
