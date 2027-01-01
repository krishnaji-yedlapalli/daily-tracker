import 'dart:async';

import 'package:flutter/material.dart';
import 'package:app_core/core/services/cut_off_announcement_service.dart';
import 'package:app_core/core/utils/enums_type_def.dart';
import 'package:daily_tracker_feature/domain/entities/event_entity.dart';

import '../../../../domain/repository/profile_cache.dart';

/// Speaks the warning message of pending events once their cut-off time of
/// day is reached, for one dashboard visit at a time.
///
/// - Call [start] when the dashboard's daily list appears and [stop] when it
///   goes away. Each [start] forgets what earlier visits announced.
/// - Events that are already overdue when [start] runs are announced once.
/// - Warnings are spoken one at a time in cut-off order, and only for the
///   profile that was selected when [start] ran.
/// - A warning is dropped if its event is no longer pending when its turn
///   comes, or if the visit has ended.
class CutOffAnnouncer {
  CutOffAnnouncer({
    required CutOffAnnouncementService announcementService,
    required ProfileCache profileCache,
    required List<EventEntity>? Function() currentEvents,
  })  : _announcementService = announcementService,
        _profileCache = profileCache,
        _currentEvents = currentEvents;

  /// Pause before the first message of a speech run, so the warning does not
  /// clash with other sounds such as the check-in sound.
  static const Duration _speechStartDelay = Duration(seconds: 2);

  /// Upper bound for a single spoken message. Guards the queue against a TTS
  /// engine that never reports completion.
  static const Duration _speechTimeout = Duration(seconds: 30);

  final CutOffAnnouncementService _announcementService;
  final ProfileCache _profileCache;

  /// Returns today's events as they are right now, or null while not loaded.
  final List<EventEntity>? Function() _currentEvents;

  /// One-shot timer that waits for the next minute boundary.
  Timer? _alignTimer;

  /// Checks cut-offs every minute, starting at a minute boundary.
  Timer? _cronTimer;

  /// Event IDs already announced during the current visit, so a warning is
  /// spoken at most once per event per visit.
  final Set<String> _announcedEventIds = {};

  /// Event IDs waiting to be spoken, in cut-off order.
  final List<String> _announcementQueue = [];

  bool _isMonitoring = false;
  bool _isSpeaking = false;
  bool _isDisposed = false;

  /// Changes whenever monitoring starts or stops, so asynchronous work that
  /// began in an earlier visit can detect that it is stale.
  int _generation = 0;

  /// The profile whose dashboard is being monitored.
  String? _monitoredProfileId;

  /// Starts announcements for one dashboard visit.
  ///
  /// Forgets what was announced in earlier visits, remembers the selected
  /// profile, checks right away for overdue events and then checks at every
  /// minute boundary. Returns a token to pass to [stop].
  int start() {
    _cancelTimers();
    _announcedEventIds.clear();
    _announcementQueue.clear();
    _isMonitoring = true;
    _monitoredProfileId = _currentProfileId();
    final token = ++_generation;

    _checkCutOffs();
    _scheduleMinuteAlignedChecks();
    return token;
  }

  /// Stops announcements and silences any message being spoken.
  ///
  /// When [token] is given and a newer visit has already started, the call is
  /// ignored so a late stop cannot cancel the new visit.
  void stop([int? token]) {
    if (token != null && token != _generation) return;
    _isMonitoring = false;
    _generation++;
    _monitoredProfileId = null;
    _cancelTimers();
    _announcementQueue.clear();
    _announcementService.stop().catchError((_) {});
  }

  /// Stops everything and releases the speech service. Call once, when the
  /// owner is closed.
  Future<void> dispose() {
    _isDisposed = true;
    _isMonitoring = false;
    _generation++;
    _monitoredProfileId = null;
    _cancelTimers();
    _announcementQueue.clear();
    return _announcementService.dispose();
  }

  void _cancelTimers() {
    _alignTimer?.cancel();
    _alignTimer = null;
    _cronTimer?.cancel();
    _cronTimer = null;
  }

  /// Waits for the next minute boundary, then checks every minute from there.
  /// Cut-offs have minute precision, so a warning is spoken within moments of
  /// its minute starting instead of up to a minute late.
  void _scheduleMinuteAlignedChecks() {
    final now = DateTime.now();
    final nextMinute =
        DateTime(now.year, now.month, now.day, now.hour, now.minute + 1);
    _alignTimer = Timer(nextMinute.difference(now), () {
      _alignTimer = null;
      if (!_isMonitoring) return;
      _checkCutOffs();
      _cronTimer =
          Timer.periodic(const Duration(minutes: 1), (_) => _checkCutOffs());
    });
  }

  String? _currentProfileId() {
    try {
      return _profileCache.profileId;
    } catch (_) {
      // No profile selected, or the cache was reset (for example on logout).
      return null;
    }
  }

  bool _isMonitoredProfileActive() {
    final monitored = _monitoredProfileId;
    return monitored != null && _currentProfileId() == monitored;
  }

  bool _isActive(int generation) =>
      _isMonitoring && generation == _generation && _isMonitoredProfileActive();

  /// Queues the warning for every pending event whose cut-off time-of-day has
  /// been reached and that has not been announced during this visit.
  ///
  /// Events that are already overdue are included, so opening the dashboard
  /// after a cut-off still announces it once.
  void _checkCutOffs() {
    if (!_isMonitoring || !_isMonitoredProfileActive()) return;
    final events = _currentEvents();
    if (events == null) return;

    final now = TimeOfDay.now();
    final nowInMinutes = now.hour * 60 + now.minute;

    final due = <({String id, int cutOffInMinutes, int position})>[];
    for (var i = 0; i < events.length; i++) {
      final event = events[i];
      final id = event.id;
      final cutOff = event.cutOffTime;
      if (id == null || cutOff == null) continue;
      if (event.status != EventStatus.pending.name) continue;
      if (!_hasWarningMessage(event)) continue;
      if (_announcedEventIds.contains(id)) continue;

      // Compare hour and minute only — ignore the date.
      final cutOffInMinutes = cutOff.hour * 60 + cutOff.minute;
      if (nowInMinutes < cutOffInMinutes) continue;

      due.add((id: id, cutOffInMinutes: cutOffInMinutes, position: i));
    }
    if (due.isEmpty) return;

    due.sort((a, b) {
      final byCutOff = a.cutOffInMinutes.compareTo(b.cutOffInMinutes);
      return byCutOff != 0 ? byCutOff : a.position.compareTo(b.position);
    });
    for (final item in due) {
      _announcedEventIds.add(item.id);
      _announcementQueue.add(item.id);
    }
    _speakQueuedWarnings();
  }

  bool _hasWarningMessage(EventEntity event) =>
      event.warningMessage?.trim().isNotEmpty ?? false;

  /// Returns the warning to speak for [eventId], or null when the event is no
  /// longer pending or no longer has a message.
  String? _warningToSpeak(String eventId) {
    final events = _currentEvents();
    if (events == null) return null;
    for (final event in events) {
      if (event.id != eventId) continue;
      if (event.status != EventStatus.pending.name) return null;
      return _hasWarningMessage(event) ? event.warningMessage : null;
    }
    return null;
  }

  /// Speaks queued warnings one at a time. Before each message the event is
  /// checked again, so a task that was started, completed or skipped while
  /// waiting is not announced, and speech stops once the visit has ended.
  Future<void> _speakQueuedWarnings() async {
    if (_isSpeaking) return;
    _isSpeaking = true;
    final generation = _generation;
    try {
      await Future<void>.delayed(_speechStartDelay);
      while (_isActive(generation) && _announcementQueue.isNotEmpty) {
        final message = _warningToSpeak(_announcementQueue.removeAt(0));
        if (message == null) continue;
        try {
          await _announcementService.speak(message).timeout(_speechTimeout);
        } catch (_) {
          // A failed or stuck message must not block the ones behind it.
        }
      }
    } finally {
      _isSpeaking = false;
    }

    // Warnings queued by a newer visit while this run was winding down.
    if (!_isDisposed &&
        _isActive(_generation) &&
        _announcementQueue.isNotEmpty) {
      _speakQueuedWarnings();
    }
  }
}
