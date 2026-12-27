import 'dart:async';
import 'dart:math' as math;

import 'package:sensors_plus/sensors_plus.dart';

import '../clock.dart';
import 'motion.dart';

/// Device IMU source. Reads platform sensor streams, aligns all sensors to a
/// fixed 25 Hz frame tick in Dart, and exposes the same byte-agnostic model as
/// synthetic demo motion. Sensor event timestamps use receipt on our monotonic
/// clock; this avoids platform-specific timestamp unit differences.
class DeviceMotionSource implements MotionSource {
  DeviceMotionSource({AppClock? clock, this.enableHardwareSensors = true})
    : _clock = clock ?? AppClock();

  final AppClock _clock;
  final bool enableHardwareSensors;

  final _frames = StreamController<MotionFrame>.broadcast();
  final _rawAccel = StreamController<List<double>>.broadcast();

  StreamSubscription<AccelerometerEvent>? _accelSub;
  StreamSubscription<UserAccelerometerEvent>? _linearSub;
  StreamSubscription<GyroscopeEvent>? _gyroSub;
  Timer? _timer;

  List<double>? _lastRaw;
  int _lastRawAtUs = 0;
  List<double>? _lastLinear;
  int _lastLinearAtUs = 0;
  List<double>? _lastGyro;
  int _lastGyroAtUs = 0;
  bool _rawFailed = false;
  bool _linearFailed = false;
  bool _gyroFailed = false;
  bool _demo = false;
  bool _running = false;
  Future<void> _lifecycle = Future.value();
  int _demoStartUs = 0;
  int _tick = 0;

  @override
  Stream<MotionFrame> get frames => _frames.stream;

  @override
  Stream<List<double>> get rawAccel => _rawAccel.stream;

  @override
  bool get isRunning => _running;

  bool get hasRawSensor => !_rawFailed && (_lastRaw != null || _demo);
  bool get hasLinearSensor => !_linearFailed && (_lastLinear != null || _demo);
  bool get hasGyroSensor => !_gyroFailed && (_lastGyro != null || _demo);

  @override
  Future<void> start({bool demo = false}) => _serialize(() async {
    if (_running && _demo == demo) return;
    await _stop();
    _demo = demo;
    _running = true;
    _demoStartUs = _clock.nowMonoUs();
    _tick = 0;
    _lastRaw = null;
    _lastLinear = null;
    _lastGyro = null;
    _rawFailed = false;
    _linearFailed = false;
    _gyroFailed = false;

    if (!demo && enableHardwareSensors) {
      try {
        _accelSub =
            accelerometerEventStream(
              samplingPeriod: SensorInterval.gameInterval,
            ).listen(
              (e) {
                final v = [e.x, e.y, e.z];
                _lastRaw = v;
                _lastRawAtUs = _clock.nowMonoUs();
                if (!_rawAccel.isClosed) _rawAccel.add(v);
              },
              onError: (_) => _rawFailed = true,
              cancelOnError: false,
            );
        _linearSub =
            userAccelerometerEventStream(
              samplingPeriod: SensorInterval.gameInterval,
            ).listen(
              (e) {
                _lastLinear = [e.x, e.y, e.z];
                _lastLinearAtUs = _clock.nowMonoUs();
              },
              onError: (_) => _linearFailed = true,
              cancelOnError: false,
            );
        _gyroSub =
            gyroscopeEventStream(samplingPeriod: SensorInterval.gameInterval)
                .listen(
                  (e) {
                    _lastGyro = [e.x, e.y, e.z];
                    _lastGyroAtUs = _clock.nowMonoUs();
                  },
                  onError: (_) => _gyroFailed = true,
                  cancelOnError: false,
                );
      } catch (_) {
        _rawFailed = true;
        _linearFailed = true;
        _gyroFailed = true;
      }
    } else if (!demo) {
      _rawFailed = true;
      _linearFailed = true;
      _gyroFailed = true;
    }

    _timer = Timer.periodic(const Duration(milliseconds: 40), (_) => _onTick());
  });

  Future<void> _serialize(Future<void> Function() operation) {
    final result = _lifecycle.then((_) => operation());
    _lifecycle = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return result;
  }

  void _onTick() {
    if (!_running) return;
    final nowMono = _clock.nowMonoUs();
    final nowUtc = _clock.nowUtcMs();
    _tick++;

    List<double>? fresh(List<double>? v, int atUs, bool failed) {
      if (failed || v == null) return null;
      if (nowMono - atUs > 600000) return null;
      return v;
    }

    List<double>? raw;
    List<double>? linear;
    List<double>? gyro;
    if (_demo) {
      final t = (nowMono - _demoStartUs) / 1000000.0;
      final noise = math.sin(_tick * 1.7) * 0.04;
      final long = 2.25 * math.sin(t * 0.62) + 0.7 * math.sin(t * 1.9);
      final lat = 1.25 * math.sin(t * 0.23) + 0.35 * math.sin(t * 1.1);
      final vert = 0.35 * math.sin(t * 1.4);
      linear = [lat + noise, long, vert];
      raw = [linear[0], linear[1], linear[2] + standardGravity];
      gyro = [
        0.05 * math.sin(t * 0.4),
        0.02 * math.sin(t * 0.5),
        0.18 * math.sin(t * 0.23),
      ];
      if (!_rawAccel.isClosed) _rawAccel.add(raw);
    } else {
      raw = fresh(_lastRaw, _lastRawAtUs, _rawFailed);
      linear = fresh(_lastLinear, _lastLinearAtUs, _linearFailed);
      gyro = fresh(_lastGyro, _lastGyroAtUs, _gyroFailed);
    }
    if (raw == null && linear == null && gyro == null) return;
    if (!_frames.isClosed) {
      _frames.add(
        MotionFrame(
          tsUtcMs: nowUtc,
          monoUs: nowMono,
          rawAccel: raw == null ? null : [raw[0], raw[1], raw[2]],
          linearAccel: linear == null
              ? null
              : [linear[0], linear[1], linear[2]],
          gyro: gyro == null ? null : [gyro[0], gyro[1], gyro[2]],
        ),
      );
    }
  }

  @override
  Future<void> stop() => _serialize(_stop);

  Future<void> _stop() async {
    _running = false;
    _timer?.cancel();
    _timer = null;
    await _accelSub?.cancel();
    await _linearSub?.cancel();
    await _gyroSub?.cancel();
    _accelSub = null;
    _linearSub = null;
    _gyroSub = null;
  }
}

/// Manual test/demo source that emits deterministic frames without plugins.
class ReplayMotionSource implements MotionSource {
  ReplayMotionSource({List<MotionFrame>? frames})
    : _framesToEmit = frames ?? const [];

  final List<MotionFrame> _framesToEmit;
  final _frames = StreamController<MotionFrame>.broadcast();
  final _raw = StreamController<List<double>>.broadcast();
  bool _running = false;

  @override
  Stream<MotionFrame> get frames => _frames.stream;

  @override
  Stream<List<double>> get rawAccel => _raw.stream;

  @override
  bool get isRunning => _running;

  @override
  Future<void> start({bool demo = false}) async {
    _running = true;
    for (final f in _framesToEmit) {
      _frames.add(f);
      if (f.rawAccel != null) _raw.add(f.rawAccel!);
    }
  }

  @override
  Future<void> stop() async {
    _running = false;
  }
}
