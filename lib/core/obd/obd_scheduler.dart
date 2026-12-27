import 'dart:async';

import '../clock.dart';
import 'pid.dart';

class ObdPidStats {
  ObdPidStats({required this.pid, required this.name});
  final String pid;
  final String name;
  int attempts = 0;
  int valid = 0;
  int unavailable = 0;
  int invalid = 0;
  int timeouts = 0;
  int rttSamples = 0;
  int rttSumMs = 0;
  int lastRttMs = 0;
  int lastAttemptMs = 0;
  int lastValidMs = 0;
  String lastStatus = '';

  double get avgRttMs => rttSamples == 0 ? 0 : rttSumMs / rttSamples;

  Map<String, dynamic> toJson() => {
    'pid': pid,
    'name': name,
    'attempts': attempts,
    'valid': valid,
    'unavailable': unavailable,
    'invalid': invalid,
    'timeouts': timeouts,
    'avgRttMs': avgRttMs,
    'lastRttMs': lastRttMs,
    'lastAttemptMs': lastAttemptMs,
    'lastValidMs': lastValidMs,
    'lastStatus': lastStatus,
  };
}

class ObdSchedulerSnapshot {
  ObdSchedulerSnapshot({
    required this.running,
    required this.degradeLevel,
    required this.totalErrors,
    required this.stats,
    required this.actualHz,
  });
  final bool running;
  final int degradeLevel;
  final int totalErrors;
  final List<ObdPidStats> stats;
  final Map<String, double> actualHz;
}

/// Sequential adaptive poller. It never overlaps requests; one executor at a time.
class ObdScheduler {
  ObdScheduler({
    required List<PidDefinition> pids,
    required this._execute,
    required AppClock clock,
    this.onReading,
    this.onStats,
    this.onError,
    Future<void> Function(Duration)? wait,
    int Function()? nowMs,
  }) : _pids = pids,
       _clock = clock,
       _wait = wait ?? Future<void>.delayed,
       _nowMs = nowMs ?? (() => clock.nowMonoUs() ~/ 1000) {
    for (final p in pids) {
      _stats[p.pid] = ObdPidStats(pid: p.pid, name: p.name);
    }
  }

  final List<PidDefinition> _pids;
  final Future<PidReading> Function(PidDefinition) _execute;
  final AppClock _clock;
  final Future<void> Function(Duration) _wait;
  final int Function() _nowMs;
  final void Function(PidReading)? onReading;
  final void Function(ObdSchedulerSnapshot)? onStats;
  final void Function(Object error, StackTrace stack)? onError;

  final Map<String, ObdPidStats> _stats = {};
  final Map<String, int> _lastAttempt = {};
  final Map<String, List<int>> _validTimes = {};

  bool _running = false;
  bool _loopActive = false;
  Completer<void>? _done;
  late int _startedAtMs;
  int _degradeLevel = 0;
  int _consecutiveErrors = 0;
  int _consecutiveGood = 0;
  int _totalErrors = 0;

  bool get isRunning => _running;

  ObdSchedulerSnapshot get snapshot => ObdSchedulerSnapshot(
    running: _running,
    degradeLevel: _degradeLevel,
    totalErrors: _totalErrors,
    stats: _stats.values.toList(),
    actualHz: {for (final e in _validTimes.entries) e.key: _hz(e.value)},
  );

  double _hz(List<int> times) {
    final now = _nowMs();
    times.removeWhere((t) => now - t > 10000);
    if (times.length < 2) return 0;
    final span = (times.last - times.first) / 1000.0;
    if (span <= 0) return 0;
    return (times.length - 1) / span;
  }

  void start() {
    if (_running) return;
    _running = true;
    _startedAtMs = _nowMs();
    _done = Completer<void>();
    _loop();
  }

  Future<void> stop() async {
    _running = false;
    final done = _done;
    if (done != null && !done.isCompleted) await done.future;
  }

  void _loop() async {
    _loopActive = true;
    try {
      while (_running) {
        final now = _nowMs();
        final due = _pick(now);
        if (due == null) {
          await _wait(const Duration(milliseconds: 80));
          continue;
        }
        if (due.waitMs > 0) {
          await _wait(Duration(milliseconds: due.waitMs.clamp(10, 80)));
          continue;
        }
        final pid = due.pid;
        _lastAttempt[pid.pid] = now;
        PidReading reading;
        try {
          reading = await _execute(pid);
        } catch (e, st) {
          onError?.call(e, st);
          reading = PidReading(
            pid: pid.pid,
            name: pid.name,
            unit: pid.unit,
            status: PidStatus.unavailable,
            tsUtcMs: _clock.nowUtcMs(),
            source: 'obd',
            monoUs: _clock.nowMonoUs(),
            error: e.toString(),
          );
        }
        _record(pid, reading);
        if (!_running) break;
        onReading?.call(reading);
        onStats?.call(snapshot);
      }
    } catch (e, st) {
      onError?.call(e, st);
    } finally {
      _loopActive = false;
      if (_done != null && !_done!.isCompleted) _done!.complete();
    }
  }

  _Due? _pick(int nowMs) {
    final scale = switch (_degradeLevel) {
      1 => 1.6,
      2 => 2.6,
      _ => 1.0,
    };
    final maxPriority = switch (_degradeLevel) {
      2 => 0,
      1 => 1,
      _ => 2,
    };
    _Due? best;
    for (final p in _pids) {
      if (p.priority > maxPriority) continue;
      final intervalMs = (p.interval.inMilliseconds * scale).round();
      final last = _lastAttempt[p.pid];
      // The first request is due at startup. Keep overdue deadlines ordered.
      final dueAt = last == null ? _startedAtMs : last + intervalMs;
      final wait = dueAt - nowMs;
      if (best == null ||
          wait < best.waitMs ||
          (wait == best.waitMs && p.priority < best.pid.priority)) {
        best = _Due(p, wait);
      }
    }
    return best;
  }

  void _record(PidDefinition pid, PidReading reading) {
    final now = _nowMs();
    final st = _stats[pid.pid]!;
    st.attempts++;
    st.lastAttemptMs = now;
    st.lastStatus = reading.status.name;
    if (reading.rttMs != null) {
      st.rttSamples++;
      st.rttSumMs += reading.rttMs!;
      st.lastRttMs = reading.rttMs!;
    }
    if (reading.status == PidStatus.valid) {
      st.valid++;
      st.lastValidMs = now;
      final times = _validTimes.putIfAbsent(pid.pid, () => []);
      times.add(now);
      _consecutiveErrors = 0;
      _consecutiveGood++;
      if (_consecutiveGood >= 8 && _degradeLevel > 0) {
        _degradeLevel--;
        _consecutiveGood = 0;
      }
    } else if (reading.status == PidStatus.invalid) {
      st.invalid++;
      _markError(reading.error == 'timeout');
    } else if (reading.status == PidStatus.unavailable) {
      st.unavailable++;
      _markError(reading.error == 'timeout');
    } else if (reading.status == PidStatus.stale) {
      // Last valid sample was aged by the hub; not a transport error.
    }
  }

  void _markError(bool timeout) {
    if (timeout) _totalErrors++;
    _consecutiveErrors++;
    _consecutiveGood = 0;
    if (_consecutiveErrors >= 5) {
      _degradeLevel = 2;
    } else if (_consecutiveErrors >= 2) {
      _degradeLevel = _degradeLevel < 1 ? 1 : _degradeLevel;
    }
  }

  bool get isLoopActive => _loopActive;
}

class _Due {
  _Due(this.pid, this.waitMs);
  final PidDefinition pid;
  final int waitMs;
}
