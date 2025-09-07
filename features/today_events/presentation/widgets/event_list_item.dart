import 'package:flutter/material.dart';
import 'package:sample_latest/core/device/config/device_configurations.dart';
import 'package:sample_latest/core/device/widgets/responsive_widgets.dart';
import 'package:sample_latest/core/mixins/date_formats.dart';
import 'package:sample_latest/core/mixins/helper_methods.dart';
import 'package:sample_latest/core/utils/enums_type_def.dart';
import 'package:sample_latest/features/daily_tracker/domain/entities/event_entity.dart';
import 'package:shimmer/shimmer.dart';

class EventListItem extends StatelessWidget with DateFormats {
  final EventEntity event;
  final bool isSelected;
  final VoidCallback onTap;

  EventListItem({
    super.key,
    required this.event,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    var statusConfig = _geStatus(event.status, isSelected: isSelected);
    var time = getDateFromMillisecondsSinceEpoch(event.selectedDateTime)
        .$2
        .format(context);
    var listItem = ListTile(
        onTap: onTap,
        enabled: true,
        selected: isSelected,
        selectedTileColor: Colors.green,
        selectedColor: Colors.black,
        tileColor: _isTimeCrossed(event) ? Colors.red.withOpacity(0.2) : null,
        horizontalTitleGap: 3,
        isThreeLine: false,
        contentPadding: DeviceConfiguration.getResponsivePadding(
            horizontal: 8, vertical: 4),
        minTileHeight: 50,
        title: ResponsiveSubtitle(
          event.title,
          color: isSelected ? Colors.white : Colors.black,
          fontWeight: FontWeight.w600,
          baseFontSize: 12,
        ),
        // leading: Container(
        //     padding: const EdgeInsets.symmetric(horizontal: 4),
        //     child: IconTheme(
        //         data: IconThemeData(
        //             size: DeviceConfiguration.getResponsiveIconSize(24)),
        //         child: const Icon(Icons.event))),
        trailing: Container(
          padding: DeviceConfiguration.getResponsivePadding(
              horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
              color: statusConfig.bgColor,
              borderRadius: const BorderRadius.all(Radius.circular(15)),
              border: Border.all(color: statusConfig.borderColor)),
          child: ResponsiveSmallText(
            statusConfig.label,
            color: isSelected ? Colors.white : Colors.black,
            baseFontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: RichText(
            text: TextSpan(
                style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontSize: DeviceConfiguration.getResponsiveFontSize(12)),
                children: [
              TextSpan(text: event.description),
              const TextSpan(text: ' - '),
              TextSpan(text: time == '12:00 AM' ? 'All day' : time),
            ])));

    return event.status != EventStatus.inProgress.name
        ? listItem
        : Shimmer.fromColors(
            baseColor: Colors.red,
            highlightColor: Colors.yellow,
            child: listItem,
          );
  }

  bool _isTimeCrossed(EventEntity event) {
    if (event.selectedDateTime == 0) return false;

    final now = DateTime.now();
    final eventDateTime =
        DateTime.fromMillisecondsSinceEpoch(event.selectedDateTime);

    // This expression will be 'true' if the current time of day is after the event's time of day.
    bool isTimePassed = (now.hour * 60 + now.minute) >
        (eventDateTime.hour * 60 + eventDateTime.minute);
    return false;
  }

  ({String label, Color borderColor, Color bgColor}) _geStatus(String status,
      {bool isSelected = false}) {
    EventStatus? eventStatus =
        HelperMethods.enumFromString(EventStatus.values, status);

    return switch (eventStatus) {
      EventStatus.pending => (
          label: 'Pending',
          borderColor: isSelected ? Colors.white : Colors.blue,
          bgColor: Colors.blue.withOpacity(0.3)
        ),
      EventStatus.inProgress => (
          label: 'InProgress',
          borderColor: isSelected ? Colors.white : Colors.orange,
          bgColor: Colors.orange.withOpacity(0.3)
        ),
      EventStatus.completed => (
          label: 'Completed',
          borderColor: isSelected ? Colors.white : Colors.green,
          bgColor: isSelected
              ? Colors.red.withOpacity(0.1)
              : Colors.green.withOpacity(0.3)
        ),
      EventStatus.skip => (
          label: 'Omitted',
          borderColor: Colors.red,
          bgColor: Colors.red.withOpacity(0.3)
        ),
      _ => (
          label: 'Omitted',
          borderColor: Colors.red,
          bgColor: Colors.red.withOpacity(0.3)
        )
    };
  }
}
