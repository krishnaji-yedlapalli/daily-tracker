import 'package:daily_tracker_feature/domain/entities/event_entity.dart';
import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';
import 'package:daily_tracker_feature/domain/repository/profile_cache.dart';

class ProfileCacheImpl implements ProfileCache {
  ProfileEntity? _profile;
  List<EventEntity> _todayEvents = [];
  List<EventEntity> _userEvents = [];

  @override
  void setSelectedProfile(ProfileEntity profile) {
    _profile = profile;
  }

  @override
  String get profileId {
    final id = _profile?.id;
    if (id != null) return id;
    throw StateError('No profile selected. Call setSelectedProfile first.');
  }

  @override
  List<EventEntity> get todayEvents => _todayEvents;

  @override
  set todayEvents(List<EventEntity> events) => _todayEvents = events;

  @override
  List<EventEntity> get userEvents => _userEvents;

  @override
  set userEvents(List<EventEntity> events) => _userEvents = events;

  @override
  void reset() {
    _todayEvents.clear();
    _userEvents.clear();
    _profile = null;
  }
}
