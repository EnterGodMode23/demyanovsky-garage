import 'dart:async';

import 'package:demyanovsky_garage/core/clock.dart';
import 'package:demyanovsky_garage/core/location/location.dart';
import 'package:demyanovsky_garage/core/motion/motion.dart';
import 'package:demyanovsky_garage/core/obd/bluetooth_permission.dart';

class FakeBluetoothPermission implements BluetoothPermission {
  FakeBluetoothPermission({this.status = BluetoothPermissionStatus.granted});

  BluetoothPermissionStatus status;
  int requestCalls = 0;
  int openSettingsCalls = 0;

  @override
  Future<BluetoothPermissionStatus> request() async {
    requestCalls++;
    return status;
  }

  @override
  Future<void> openAppSettings() async {
    openSettingsCalls++;
  }
}

class FakeClock extends AppClock {
  FakeClock({this.utcMs = 1700000000000, this.monoUs = 0});

  int utcMs;
  int monoUs;

  void advance(Duration d) {
    utcMs += d.inMilliseconds;
    monoUs += d.inMicroseconds;
  }

  @override
  int nowUtcMs() => utcMs;

  @override
  int nowMonoUs() => monoUs;

  @override
  DateTime nowUtc() => DateTime.fromMillisecondsSinceEpoch(utcMs, isUtc: true);
}

class FakeLocationSource implements LocationSource {
  bool permissionGranted = true;
  int permissionCalls = 0;
  int currentCalls = 0;
  bool? lastWatchDemo;
  LocationFix? currentFix;
  Object? currentError;

  final StreamController<LocationFix> _watch =
      StreamController<LocationFix>.broadcast();
  bool _closed = false;

  @override
  Future<bool> ensurePermission() async {
    permissionCalls++;
    return permissionGranted;
  }

  @override
  Future<LocationFix> current({bool demo = false}) async {
    currentCalls++;
    final error = currentError;
    if (error != null) throw error;
    final fix = currentFix;
    if (fix == null) {
      throw const LocationException('unavailable', 'no fake fix');
    }
    return fix;
  }

  @override
  Stream<LocationFix> watch({bool demo = false}) {
    lastWatchDemo = demo;
    return _watch.stream;
  }

  void emit(LocationFix fix) {
    if (!_closed) _watch.add(fix);
  }

  @override
  Future<void> openAppSettings() async {}

  Future<void> dispose() async {
    _closed = true;
    await _watch.close();
  }
}

class FakeMotionSource implements MotionSource {
  final StreamController<MotionFrame> _frames =
      StreamController<MotionFrame>.broadcast();
  final StreamController<List<double>> _raw =
      StreamController<List<double>>.broadcast();
  bool _running = false;
  bool _closed = false;
  bool? lastDemo;
  int startCalls = 0;
  int stopCalls = 0;

  @override
  Stream<MotionFrame> get frames => _frames.stream;

  @override
  Stream<List<double>> get rawAccel => _raw.stream;

  @override
  bool get isRunning => _running;

  @override
  Future<void> start({bool demo = false}) async {
    startCalls++;
    lastDemo = demo;
    _running = true;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    _running = false;
  }

  void emit(MotionFrame frame) {
    if (_closed) return;
    _frames.add(frame);
    final raw = frame.rawAccel;
    if (raw != null) _raw.add(List<double>.of(raw));
  }

  Future<void> dispose() async {
    _closed = true;
    await _frames.close();
    await _raw.close();
  }
}
