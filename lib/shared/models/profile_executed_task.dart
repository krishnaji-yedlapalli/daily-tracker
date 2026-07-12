import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';

class ProfileExecutedTask {
  late ProfileEntity _profileEntity;

  var todayEvents = <EventEntity>[];

  var userEvents = <EventEntity>[];

  set setProfile(ProfileEntity profileEntity) {
    _profileEntity = profileEntity;
  }

  String get profileId => _profileEntity.id;
}
