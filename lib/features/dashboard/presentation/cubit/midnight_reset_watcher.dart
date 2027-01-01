import 'dart:async';
import 'package:flutter/foundation.dart';

/// Watches for the local calendar date changing while [start] is active, and
/// invokes [onNewDay] once when it does. Stops itself after firing; call
/// [start] again to watch for the next day.
class MidnightResetWatcher {
  MidnightResetWatcher({required this.onNewDay});

  final VoidCallback onNewDay;

  Timer? _timer;
  DateTime? _watchedDate;

  /// Starts watching from today. Cancels and restarts if already watching,
  /// so switching to a different profile's "today" does not accumulate
  /// multiple timers.
  void start() {
    _cancel();
    _watchedDate = _today();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => checkNow());
  }

  /// Stops watching without firing.
  void stop() {
    _cancel();
    _watchedDate = null;
  }

  /// Re-checks immediately. No-op when not currently watching.
  void checkNow() {
    final watched = _watchedDate;
    if (watched == null) return;
    if (_today() != watched) {
      stop();
      onNewDay();
    }
  }

  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  void _cancel() {
    _timer?.cancel();
    _timer = null;
  }
}
