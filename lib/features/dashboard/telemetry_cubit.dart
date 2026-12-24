import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/clock.dart';
import '../../core/obd/obd_scheduler.dart';
import '../../core/obd/obd_session.dart';
import '../../core/obd/pid.dart';

class TelemetryPoint {
  const TelemetryPoint({
    required this.tsMs,
    this.rpm,
    this.speedKmh,
    this.coolantC,
  });
  final int tsMs;
  final double? rpm;
  final double? speedKmh;
  final double? coolantC;
}

class TelemetryState {
  const TelemetryState({
    this.attached = false,
    this.readings = const {},
    this.ordered = const [],
    this.stats = const [],
    this.degradeLevel = 0,
    this.totalErrors = 0,
    this.actualHz = const {},
    this.history = const [],
    this.revision = 0,
  });

  final bool attached;
  final Map<String, PidReading> readings;
  final List<PidReading> ordered;
  final List<ObdPidStats> stats;
  final int degradeLevel;
  final int totalErrors;
  final Map<String, double> actualHz;
  final List<TelemetryPoint> history;
  final int revision;

  PidReading? operator [](String pid) => readings[pid];
  bool get hasAnyValue => ordered.any((r) => r.hasValue);
}

/// Aggregates the high-frequency PID stream into a UI snapshot at <= 5 Hz.
/// It ages valid values into `stale` without discarding the last known sample.
class TelemetryCubit extends Cubit<TelemetryState> {
  TelemetryCubit(this.clock) : super(const TelemetryState());

  final AppClock clock;
  ObdSession? _session;
  StreamSubscription<PidReading>? _readingsSub;
  StreamSubscription<ObdSchedulerSnapshot>? _statsSub;
  Timer? _emitTimer;
  Timer? _staleTimer;

  final Map<String, PidReading> _latest = {};
  final Map<String, int> _lastValidAtUtcMs = {};
  final List<TelemetryPoint> _history = [];
  ObdSchedulerSnapshot? _lastStats;
  int _revision = 0;

  void attach(ObdSession? session) {
    if (identical(_session, session)) return;
    _readingsSub?.cancel();
    _statsSub?.cancel();
    _readingsSub = null;
    _statsSub = null;
    _emitTimer?.cancel();
    _emitTimer = null;
    _staleTimer?.cancel();
    _staleTimer = null;
    _session = session;
    _latest.clear();
    _lastValidAtUtcMs.clear();
    _history.clear();
    _lastStats = null;
    if (session != null) {
      _readingsSub = session.readings.listen(_onReading, onError: (_) {});
      _statsSub = session.stats.listen((s) {
        _lastStats = s;
        _scheduleEmit();
      }, onError: (_) {});
      _staleTimer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => _scheduleEmit(immediate: true),
      );
    }
    _emitNow();
  }

  void _onReading(PidReading reading) {
    _latest[reading.pid] = reading;
    if (reading.status == PidStatus.valid) {
      _lastValidAtUtcMs[reading.pid] = reading.tsUtcMs;
    }
    _scheduleEmit();
  }

  void _scheduleEmit({bool immediate = false}) {
    if (isClosed) return;
    if (immediate) {
      _emitTimer?.cancel();
      _emitTimer = null;
      _emitNow();
      return;
    }
    if (_emitTimer != null) return;
    _emitTimer = Timer(const Duration(milliseconds: 200), () {
      _emitTimer = null;
      _emitNow();
    });
  }

  PidReading _aged(PidReading reading) {
    if (reading.status != PidStatus.valid) return reading;
    final lastValid = _lastValidAtUtcMs[reading.pid] ?? reading.tsUtcMs;
    final def = PidRegistry.byPid(reading.pid);
    final intervalMs = def?.interval.inMilliseconds ?? 2000;
    final threshold = math.max(3000, intervalMs * 3);
    if (clock.nowUtcMs() - lastValid > threshold) {
      return reading.copyWith(status: PidStatus.stale, error: 'aged');
    }
    return reading;
  }

  void _emitNow() {
    if (isClosed) return;
    final readings = <String, PidReading>{};
    for (final e in _latest.entries) {
      readings[e.key] = _aged(e.value);
    }
    final ordered = <PidReading>[];
    for (final def in PidRegistry.metrics) {
      final r = readings[def.pid];
      if (r != null) ordered.add(r);
    }
    final stats = _lastStats ?? _session?.schedulerSnapshot;
    final rpm = readings['010C'];
    final speed = readings['010D'];
    final coolant = readings['0105'];
    final point = TelemetryPoint(
      tsMs: clock.nowUtcMs(),
      rpm: rpm?.status == PidStatus.valid ? rpm!.value : null,
      speedKmh: speed?.status == PidStatus.valid ? speed!.value : null,
      coolantC: coolant?.status == PidStatus.valid ? coolant!.value : null,
    );
    if (point.rpm != null || point.speedKmh != null || point.coolantC != null) {
      _history.add(point);
      if (_history.length > 150) _history.removeAt(0);
    }
    _revision++;
    emit(
      TelemetryState(
        attached: _session != null,
        readings: readings,
        ordered: ordered,
        stats: stats?.stats ?? const [],
        degradeLevel: stats?.degradeLevel ?? 0,
        totalErrors: stats?.totalErrors ?? 0,
        actualHz: stats?.actualHz ?? const {},
        history: List.unmodifiable(_history),
        revision: _revision,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _readingsSub?.cancel();
    await _statsSub?.cancel();
    _emitTimer?.cancel();
    _staleTimer?.cancel();
    return super.close();
  }
}
