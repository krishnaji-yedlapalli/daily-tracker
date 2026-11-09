import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';

abstract class ProfileCache {
  /// Sets the currently selected profile.
  void setSelectedProfile(ProfileEntity profile);

  /// The selected profile's ID. Throws if no profile has been set.
  String get profileId;

  /// Today's events for the selected profile.
  List<EventEntity> get todayEvents;
  set todayEvents(List<EventEntity> events);

  /// All events for the selected profile.
  List<EventEntity> get userEvents;
  set userEvents(List<EventEntity> events);

  void reset();
}
