import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../clock.dart';
import '../database/app_database.dart';
import '../location/location.dart';
import '../motion/motion.dart';
import '../obd/obd_session.dart';
import '../obd/pid.dart';
import 'background.dart';

class RecordingException implements Exception {
  const RecordingException(this.code, this.message);
  final String code;
  final String message;

  @override
  String toString() => 'RecordingException($code): $message';
}

enum RecordingPhase { idle, recording, stopping }

class RecordingSnapshot {
  const RecordingSnapshot({
    required this.phase,
    this.tripId,
    this.vehicleId,
    this.startedAtUtcMs,
    this.elapsedMs = 0,
    this.demo = false,
    this.distanceM = 0,
    this.movingMs = 0,
    this.stoppedMs = 0,
    this.locationCount = 0,
    this.gapCount = 0,
    this.motionBatchCount = 0,
    this.obdSampleCount = 0,
    this.gpsHasFix = false,
    this.gpsSpeedKmh,
    this.gpsSpeedFromGps = false,
    this.gpsAccuracyM,
    this.gpsError,
    this.gpsRejectedCount = 0,
    this.imuAvailable = false,
    this.motionCalibrated = false,
    this.longitudinalG,
    this.lateralG,
    this.verticalG,
    this.magnitudeG,
    this.maxLongitudinalG,
    this.minLongitudinalG,
    this.maxLateralAbsG,
    this.maxMagnitudeG,
    this.obdBound = false,
    this.backgroundActive = false,
    this.backgroundWarning,
    this.storageError,
  });

  final RecordingPhase phase;
  final int? tripId;
  final int? vehicleId;
  final int? startedAtUtcMs;
  final int elapsedMs;
  final bool demo;
  final double distanceM;
  final int movingMs;
  final int stoppedMs;
  final int locationCount;
  final int gapCount;
  final int motionBatchCount;
  final int obdSampleCount;

  final bool gpsHasFix;
  final double? gpsSpeedKmh;
  final bool gpsSpeedFromGps;
  final double? gpsAccuracyM;
  final String? gpsError;
  final int gpsRejectedCount;

  final bool imuAvailable;
  final bool motionCalibrated;
  final double? longitudinalG;
  final double? lateralG;
  final double? verticalG;
  final double? magnitudeG;
  final double? maxLongitudinalG;
  final double? minLongitudinalG;
  final double? maxLateralAbsG;
  final double? maxMagnitudeG;

  final bool obdBound;
  final bool backgroundActive;
  final String? backgroundWarning;
  final String? storageError;

  bool get isActive =>
      phase == RecordingPhase.recording || phase == RecordingPhase.stopping;
  double get movingAvgSpeedKmh =>
      movingMs <= 0 ? 0 : distanceM / movingMs * 3.6;
}

/// Single writer for recorded trips. High-frequency GPS, IMU and OBD streams
/// are buffered and flushed in batches; UI sees a throttled aggregate snapshot.
class RecordingService {
  RecordingService({
    required this.db,
    required this.clock,
    required this.location,
    required this.motion,
    required this.background,
  }) {
    _bgSub = background.events.listen(_onBackgroundEvent, onError: (_) {});
  }

  final AppDatabase db;
  final AppClock clock;
  final LocationSource location;
  final MotionSource motion;
  final RecordingBackground background;

  final _snapshots = StreamController<RecordingSnapshot>.broadcast();
  final _stopRequests = StreamController<void>.broadcast();
  StreamSubscription<String>? _bgSub;
  StreamSubscription<LocationFix>? _locationSub;
  StreamSubscription<MotionFrame>? _motionSub;
  StreamSubscription<PidReading>? _obdSub;
  ObdSession? _obdSession;

  RecordingPhase _phase = RecordingPhase.idle;
  bool _starting = false;
  Future<Trip?>? _stopFuture;
  Future<void>? _periodicFuture;
  bool _periodicBusy = false;

  int? _tripId;
  int? _vehicleId;
  int? _startedAtUtcMs;
  int _startedAtMonoUs = 0;
  bool _demo = false;
  int _tickCount = 0;

  final GpsTrackFilter _gpsFilter = GpsTrackFilter();
  final List<LocationSamplesCompanion> _pendingLocations = [];
  final List<ObdSamplesCompanion> _pendingObd = [];
  final List<MotionFrame> _motionFrames = [];
  final MotionProcessor _motionProcessor = MotionProcessor();
  bool? _motionBatchCalibrated;
  double? _motionBatchQuality;

  double _distanceM = 0;
  int _movingMs = 0;
  int _stoppedMs = 0;
  int _locationCount = 0;
  int _gapCount = 0;
  int _motionBatchCount = 0;
  int _obdSampleCount = 0;
  double _maxGpsKmh = 0;
  double _maxObdKmh = 0;
  bool _hasGps = false;
  bool _hasImu = false;
  bool _hasObd = false;

  // Live GPS
  bool _gpsHasFix = false;
  double? _gpsSpeedMps;
  bool _gpsSpeedFromGps = false;
  double? _gpsAccuracyM;
  int _lastGpsAtUtcMs = 0;
  int _lastGpsAtMonoUs = 0;
  int _lastGpsAcceptedAtUtcMs = 0;
  int _lastGpsAcceptedAtMonoUs = 0;
  String? _gpsError;
  int _gpsRejected = 0;

  // Live motion
  int _lastMotionAtUtcMs = 0;
  bool _lastMotionCalibrated = false;
  double? _liveLong;
  double? _liveLat;
  double? _liveVert;
  double? _liveMag;
  double? _maxLong;
  double? _minLong;
  double? _maxLatAbs;
  double? _maxMag;
  bool _liveHasRaw = false;
  bool _liveHasLinear = false;
  bool _liveHasGyro = false;

  // Background / diagnostics
  bool _backgroundActive = false;
  String? _backgroundWarning;
  String? _storageError;
  bool _obdBound = false;

  Stream<RecordingSnapshot> get snapshots => _snapshots.stream;

  /// Stop action from the foreground notification. The presentation bloc
  /// translates it into its normal stop transition.
  Stream<void> get stopRequests => _stopRequests.stream;

  RecordingSnapshot get currentSnapshot => _buildSnapshot();

  MotionCalibration? get calibration => _motionProcessor.calibration;

  bool get isRecording => _phase == RecordingPhase.recording;

  StreamSubscription<String>? _bgListen;

  void _onBackgroundEvent(String event) {
    if (event == 'stop') {
      if (!_stopRequests.isClosed) _stopRequests.add(null);
    } else if (event.startsWith('error:')) {
      _backgroundWarning =
          'Фоновая служба сообщила об ошибке: ${event.substring(6)}';
      _emit();
    }
  }

  RecordingSnapshot _buildSnapshot() {
    final nowUtc = clock.nowUtcMs();
    final nowMono = clock.nowMonoUs();
    final elapsed = _startedAtUtcMs == null
        ? 0
        : clock.nowUtcMs() - _startedAtUtcMs!;
    final gpsFresh = _gpsHasFix && nowUtc - _lastGpsAtUtcMs <= 6000;
    final imuFresh =
        _lastMotionAtUtcMs > 0 && nowUtc - _lastMotionAtUtcMs <= 2500;
    final gpsSpeed = gpsFresh && _gpsSpeedMps != null
        ? _gpsSpeedMps! * 3.6
        : null;
    return RecordingSnapshot(
      phase: _phase,
      tripId: _tripId,
      vehicleId: _vehicleId,
      startedAtUtcMs: _startedAtUtcMs,
      elapsedMs: elapsed,
      demo: _demo,
      distanceM: _distanceM,
      movingMs: _movingMs,
      stoppedMs: _stoppedMs,
      locationCount: _locationCount,
      gapCount: _gapCount,
      motionBatchCount: _motionBatchCount,
      obdSampleCount: _obdSampleCount,
      gpsHasFix: gpsFresh,
      gpsSpeedKmh: gpsSpeed,
      gpsSpeedFromGps: _gpsSpeedFromGps,
      gpsAccuracyM: gpsFresh ? _gpsAccuracyM : null,
      gpsError: _gpsError,
      gpsRejectedCount: _gpsRejected,
      imuAvailable: imuFresh,
      motionCalibrated: _motionProcessor.calibration != null,
      longitudinalG: imuFresh && _lastMotionCalibrated ? _liveLong : null,
      lateralG: imuFresh && _lastMotionCalibrated ? _liveLat : null,
      verticalG: imuFresh && _lastMotionCalibrated ? _liveVert : null,
      magnitudeG: imuFresh ? _liveMag : null,
      maxLongitudinalG: _maxLong,
      minLongitudinalG: _minLong,
      maxLateralAbsG: _maxLatAbs,
      maxMagnitudeG: _maxMag,
      obdBound: _obdBound,
      backgroundActive: _backgroundActive,
      backgroundWarning: _backgroundWarning,
      storageError: _storageError,
    );
  }

  RecordingSnapshot _emit() {
    final snap = _buildSnapshot();
    if (!_snapshots.isClosed) _snapshots.add(snap);
    return snap;
  }

  Future<void> initialize() async {
    await loadCalibration();
  }

  Future<MotionCalibration?> loadCalibration() async {
    try {
      final raw = await db.getSetting('motion_calibration');
      if (raw == null || raw.isEmpty) return null;
      final map = jsonDecode(raw);
      final cal = MotionCalibration.fromJson(
        map is Map<String, dynamic> ? map : null,
      );
      _motionProcessor.calibration = cal;
      _lastMotionCalibrated = cal != null;
      _emit();
      return cal;
    } catch (_) {
      return null;
    }
  }

  Future<void> setCalibration(MotionCalibration calibration) async {
    if (_phase == RecordingPhase.recording) {
      await _flushMotion(force: true);
    }
    _motionProcessor.calibration = calibration;
    await db.setSetting('motion_calibration', jsonEncode(calibration.toJson()));
    _emit();
  }

  Future<void> resetCalibration() async {
    if (_phase == RecordingPhase.recording) {
      await _flushMotion(force: true);
    }
    _motionProcessor.calibration = null;
    await db.setSetting('motion_calibration', null);
    _emit();
  }

  Future<int> start({required int vehicleId, required bool demo}) async {
    if (_phase != RecordingPhase.idle || _starting) {
      throw const RecordingException(
        'already_recording',
        'Запись уже идёт или запускается',
      );
    }
    _starting = true;
    try {
      if (!demo) {
        final granted = await location.ensurePermission();
        if (!granted) {
          throw const RecordingException(
            'location_permission_denied',
            'Нужен доступ к геолокации (разрешение или включённая служба GPS).',
          );
        }
      }
      if (_phase != RecordingPhase.idle) {
        throw const RecordingException(
          'already_recording',
          'Запись уже запущена',
        );
      }
      await loadCalibration();

      final nowUtc = clock.nowUtcMs();
      final nowMono = clock.nowMonoUs();
      final tripId = await db.insertTrip(
        TripsCompanion.insert(
          vehicleId: vehicleId,
          startedAtUtcMs: nowUtc,
          startMonoUs: Value(nowMono),
          status: 'recording',
          demo: Value(demo),
          updatedAtUtcMs: nowUtc,
        ),
      );

      _tripId = tripId;
      _vehicleId = vehicleId;
      _startedAtUtcMs = nowUtc;
      _startedAtMonoUs = nowMono;
      _demo = demo;
      _gpsFilter.reset();
      _pendingLocations.clear();
      _pendingObd.clear();
      _motionFrames.clear();
      _motionBatchCalibrated = null;
      _motionBatchQuality = null;
      _distanceM = 0;
      _movingMs = 0;
      _stoppedMs = 0;
      _locationCount = 0;
      _gapCount = 0;
      _motionBatchCount = 0;
      _obdSampleCount = 0;
      _maxGpsKmh = 0;
      _maxObdKmh = 0;
      _hasGps = false;
      _hasImu = false;
      _hasObd = false;
      _gpsHasFix = false;
      _gpsSpeedMps = null;
      _gpsSpeedFromGps = false;
      _gpsAccuracyM = null;
      _lastGpsAtUtcMs = 0;
      _lastGpsAtMonoUs = 0;
      _lastGpsAcceptedAtUtcMs = 0;
      _lastGpsAcceptedAtMonoUs = 0;
      _gpsError = null;
      _gpsRejected = 0;
      _lastMotionAtUtcMs = 0;
      _lastMotionCalibrated = _motionProcessor.calibration != null;
      _liveLong = null;
      _liveLat = null;
      _liveVert = null;
      _liveMag = null;
      _maxLong = null;
      _minLong = null;
      _maxLatAbs = null;
      _maxMag = null;
      _liveHasRaw = false;
      _liveHasLinear = false;
      _liveHasGyro = false;
      _backgroundActive = false;
      _backgroundWarning = null;
      _storageError = null;
      _tickCount = 0;
      _phase = RecordingPhase.recording;

      // Subscribe before starting sources: broadcast streams only replay events
      // emitted after subscription, and demo source may begin immediately.
      _motionSub = motion.frames.listen(
        _onMotion,
        onError: (_) {
          _lastMotionAtUtcMs = 0;
          _emit();
        },
      );
      _locationSub = location
          .watch(demo: demo)
          .listen(
            _onLocation,
            onError: (Object e) => _onLocationError(e),
            onDone: () {
              if (_phase == RecordingPhase.recording) {
                _gpsError = 'gps_stream_closed';
                _emit();
              }
            },
          );
      motion.start(demo: demo);
      _emit();

      try {
        final started = await background.start(connectedDevice: _obdBound);
        if (_tripId == tripId) {
          _backgroundActive = started;
          if (!started) {
            _backgroundWarning = 'Фоновая служба Android недоступна; запись идёт, пока приложение активно.';
          }
          _emit();
        }
      } catch (e) {
        if (_tripId == tripId) {
          _backgroundActive = false;
          _backgroundWarning = 'Не удалось запустить фоновую службу: $e';
          _emit();
        }
      }

      if (_tripId == tripId && _phase == RecordingPhase.recording) {
        _timer = Timer.periodic(
          const Duration(milliseconds: 500),
          (_) => _schedulePeriodic(),
        );
      }
      return tripId;
    } finally {
      _starting = false;
    }
  }

  Timer? _timer;

  void _schedulePeriodic() {
    if (_periodicBusy || _phase == RecordingPhase.idle) return;
    final f = _periodic();
    _periodicFuture = f;
  }

  Future<void> _periodic() async {
    if (_periodicBusy) return;
    _periodicBusy = true;
    try {
      await _flushLocation();
      await _flushObd();
      await _flushMotion();
      _tickCount++;
      if (_phase == RecordingPhase.recording && _tickCount.isEven) {
        await _updateTripRow();
      }
      if (_phase != RecordingPhase.idle) _emit();
    } finally {
      _periodicBusy = false;
    }
  }

  void _onLocation(LocationFix raw) {
    if (_phase != RecordingPhase.recording || _tripId == null) return;
    final now = clock.nowUtcMs();
    _lastGpsAtUtcMs = now;
    final prev = _gpsFilter.lastAccepted;
    final prevSegment = _gpsFilter.segment;
    final result = _gpsFilter.add(raw, nowUtcMs: now);
    if (!result.accepted) {
      _gpsRejected++;
      _emit();
      return;
    }
    _gpsError = null;
    var fix = raw;
    // Compute a clearly marked fallback speed only when the location API did
    // not provide one and we have two accepted points in the same segment.
    if (fix.speedMps == null && prev != null && result.segment == prevSegment) {
      final dt = (fix.tsUtcMs - prev.tsUtcMs) / 1000.0;
      if (dt > 0) {
        fix = fix.copyWith(
          speedMps: result.distanceDeltaM / dt,
          speedFromGps: false,
        );
      }
    }
    final mono = fix.monoUs != 0 ? fix.monoUs : clock.nowMonoUs();
    _pendingLocations.add(
      LocationSamplesCompanion.insert(
        tripId: _tripId!,
        tsUtcMs: fix.tsUtcMs,
        monoUs: mono,
        lat: fix.lat,
        lon: fix.lon,
        accuracyM: fix.accuracyM,
        altitudeM: Value(fix.altitudeM),
        altitudeAccuracyM: Value(fix.altitudeAccuracyM),
        speedMps: Value(fix.speedMps),
        speedAccuracyMps: Value(fix.speedAccuracyMps),
        speedFromGps: Value(fix.speedFromGps),
        headingDeg: Value(fix.headingDeg),
        accepted: true,
        rejectReason: const Value(null),
        distanceDeltaM: Value(result.distanceDeltaM),
        segment: Value(result.segment),
        source: fix.source,
        demo: Value(fix.demo),
      ),
    );
    if (_pendingLocations.length > 600) {
      _pendingLocations.removeAt(0);
      _storageError = 'buffer_overflow_gps';
    }

    _distanceM += result.distanceDeltaM;
    _locationCount++;
    _hasGps = true;
    _gpsHasFix = true;
    _gpsAccuracyM = fix.accuracyM;
    _gpsSpeedMps = fix.speedMps;
    _gpsSpeedFromGps = fix.speedFromGps && fix.speedMps != null;
    _lastGpsAtUtcMs = now;
    _lastGpsAtMonoUs = mono;
    _lastGpsAcceptedAtUtcMs = fix.tsUtcMs;
    _lastGpsAcceptedAtMonoUs = mono;
    if (prev != null && result.segment != prevSegment) {
      _gapCount++;
    }
    if (prev != null && result.segment == prevSegment) {
      final dtMs = fix.tsUtcMs - prev.tsUtcMs;
      if (dtMs > 0 && dtMs <= _gpsFilter.gapMs) {
        final speed = fix.speedMps ?? (result.distanceDeltaM / (dtMs / 1000.0));
        final moving =
            speed > 1.0 || (result.distanceDeltaM / (dtMs / 1000.0)) > 0.8;
        if (moving) {
          _movingMs += dtMs;
        } else {
          _stoppedMs += dtMs;
        }
      }
    }
    if (fix.speedMps != null && fix.speedMps!.isFinite) {
      final kmh = fix.speedMps! * 3.6;
      if (kmh > _maxGpsKmh && kmh < 400) _maxGpsKmh = kmh;
    }
    _emit();
  }

  void _onLocationError(Object error) {
    if (error is LocationException) {
      _gpsError = error.code;
    } else {
      _gpsError = 'gps_unavailable';
    }
    _emit();
  }

  void _onMotion(MotionFrame frame) {
    if (_phase != RecordingPhase.recording || _tripId == null) return;
    final processed = _motionProcessor.applyCalibration(frame);
    final calibratedNow = _motionProcessor.calibration != null;
    final live = _motionProcessor.process(processed);
    _motionFrames.add(processed);
    _motionBatchCalibrated ??= calibratedNow;
    if (_motionBatchQuality == null && calibratedNow) {
      _motionBatchQuality = _motionProcessor.calibration!.quality;
    }
    _lastMotionAtUtcMs = clock.nowUtcMs();
    _lastMotionCalibrated = calibratedNow;
    _liveHasRaw = processed.rawAccel != null;
    _liveHasLinear = processed.linearAccel != null;
    _liveHasGyro = processed.gyro != null;
    _liveMag = live.magnitudeG.isFinite ? live.magnitudeG : null;
    if (calibratedNow && live.longitudinalG != null) {
      _liveLong = live.longitudinalG;
      _liveLat = live.lateralG;
      _liveVert = live.verticalG;
    } else {
      _liveLong = null;
      _liveLat = null;
      _liveVert = null;
    }
    if (_motionFrames.length > 500) {
      // ~20 s at 25 Hz; a stuck batch never grows without bound.
      _motionFrames.removeRange(0, _motionFrames.length - 500);
      _storageError = 'buffer_overflow_imu';
    }
  }

  Future<void> _flushLocation() async {
    if (_pendingLocations.isEmpty) return;
    final batch = List<LocationSamplesCompanion>.of(_pendingLocations);
    _pendingLocations.clear();
    try {
      await db.insertLocationBatch(batch);
    } catch (_) {
      _storageError = 'gps_write_failed';
      _pendingLocations.insertAll(0, batch);
      while (_pendingLocations.length > 600) {
        _pendingLocations.removeAt(0);
      }
    }
  }

  Future<void> _flushObd() async {
    if (_pendingObd.isEmpty) return;
    final batch = List<ObdSamplesCompanion>.of(_pendingObd);
    _pendingObd.clear();
    try {
      await db.insertObdBatch(batch);
      _obdSampleCount += batch.length;
    } catch (_) {
      _storageError = 'obd_write_failed';
      _pendingObd.insertAll(0, batch);
      while (_pendingObd.length > 600) {
        _pendingObd.removeAt(0);
      }
    }
  }

  Future<void> _flushMotion({bool force = false}) async {
    if (_motionFrames.isEmpty || _tripId == null) return;
    final first = _motionFrames.first;
    final last = _motionFrames.last;
    final ageMs = clock.nowUtcMs() - last.tsUtcMs;
    if (!force && _motionFrames.length < 25 && ageMs < 1200) return;

    final frames = List<MotionFrame>.of(_motionFrames);
    _motionFrames.clear();
    final calibrated =
        _motionBatchCalibrated ?? (_motionProcessor.calibration != null);
    final quality =
        _motionBatchQuality ?? _motionProcessor.calibration?.quality;
    _motionBatchCalibrated = null;
    _motionBatchQuality = null;

    final hasAccel = frames.any((f) => f.rawAccel != null);
    final hasLinear = frames.any((f) => f.linearAccel != null);
    final hasGyro = frames.any((f) => f.gyro != null);
    if (!hasAccel && !hasLinear && !hasGyro) return;

    final spanMs = last.tsUtcMs - first.tsUtcMs;
    final durationMs = spanMs <= 0 ? math.max(1, frames.length) * 40 : spanMs;
    final nominalHz = ((frames.length * 1000) / math.max(durationMs, 1))
        .round()
        .clamp(1, 100);
    final packed = MotionPacker.pack(frames);
    final peaks = summarizeMotionFrames(frames, calibrated: calibrated);
    final tripId = _tripId!;
    try {
      await db.insertMotionBatch(
        MotionBatchesCompanion.insert(
          tripId: tripId,
          startUtcMs: first.tsUtcMs,
          startMonoUs: first.monoUs,
          durationMs: durationMs,
          frameCount: frames.length,
          nominalHz: nominalHz,
          packedData: packed,
          hasAccel: Value(hasAccel),
          hasLinear: Value(hasLinear),
          hasGyro: Value(hasGyro),
          calibrated: Value(calibrated),
          calibrationQuality: Value(quality),
          maxLongitudinalG: Value(peaks.maxLongitudinalG),
          minLongitudinalG: Value(peaks.minLongitudinalG),
          maxLateralAbsG: Value(peaks.maxLateralAbsG),
          maxMagnitudeG: Value(peaks.maxMagnitudeG),
          source: frames.any((_) => _demo) ? 'demo_imu' : 'imu',
          demo: Value(_demo),
        ),
      );
    } catch (_) {
      _storageError = 'imu_write_failed';
      return;
    }
    _motionBatchCount++;
    _hasImu = true;
    final pMax = peaks.maxLongitudinalG;
    final pMin = peaks.minLongitudinalG;
    final pLat = peaks.maxLateralAbsG;
    final pMag = peaks.maxMagnitudeG;
    if (pMax != null)
      _maxLong = _maxLong == null ? pMax : math.max(_maxLong!, pMax);
    if (pMin != null)
      _minLong = _minLong == null ? pMin : math.min(_minLong!, pMin);
    if (pLat != null)
      _maxLatAbs = _maxLatAbs == null ? pLat : math.max(_maxLatAbs!, pLat);
    if (pMag != null)
      _maxMag = _maxMag == null ? pMag : math.max(_maxMag!, pMag);
  }

  /// Connects/disconnects the optional OBD source without affecting GPS/IMU
  /// recording. Passing a new session replaces the previous subscription.
  void attachObdSession(ObdSession? session) {
    _obdSub?.cancel();
    _obdSub = null;
    _obdSession = session;
    _obdBound = session != null;
    if (session != null) {
      _obdSub = session.readings.listen(_onObdReading, onError: (_) {});
      if (_phase == RecordingPhase.recording && _backgroundActive) {
        // Upgrade the foreground service type best-effort when OBD is present.
        unawaited(
          background.start(connectedDevice: true).catchError((_) => false),
        );
      }
    }
    _emit();
  }

  ObdSession? get attachedObdSession => _obdSession;

  void _onObdReading(PidReading reading) {
    if (_phase != RecordingPhase.recording || _tripId == null) return;
    final value = reading.value;
    if (reading.status != PidStatus.valid || value == null || !value.isFinite)
      return;
    final session = _obdSession;
    if (session == null) return;
    final entry = ObdSamplesCompanion.insert(
      tripId: _tripId!,
      tsUtcMs: reading.tsUtcMs,
      monoUs: reading.monoUs,
      pid: reading.pid,
      name: reading.name,
      value: value,
      unit: reading.unit,
      quality: reading.status.name,
      source: reading.source,
      rawHex: Value(reading.rawHex),
      demo: Value(session.demo),
    );
    _pendingObd.add(entry);
    if (_pendingObd.length > 800) {
      _pendingObd.removeAt(0);
      _storageError = 'buffer_overflow_obd';
    }
    _hasObd = true;
    if (reading.pid == '010D' && value > _maxObdKmh && value < 400)
      _maxObdKmh = value;
    // Snapshot notifications stay on the 2 Hz timer, not per PID reading.
  }

  Future<void> _updateTripRow({String? status, bool finalWrite = false}) async {
    final id = _tripId;
    if (id == null) return;
    final knownMs = _movingMs + _stoppedMs;
    final avg = knownMs > 0 ? _distanceM / knownMs * 3.6 : 0.0;
    final movingAvg = _movingMs > 0 ? _distanceM / _movingMs * 3.6 : 0.0;
    final now = clock.nowUtcMs();
    try {
      await db.updateTrip(
        id,
        TripsCompanion(
          endedAtUtcMs: finalWrite ? Value<int?>(now) : const Value.absent(),
          status: Value(status ?? 'recording'),
          distanceM: Value(_distanceM),
          movingMs: Value(_movingMs),
          stoppedMs: Value(_stoppedMs),
          avgSpeedKmh: Value(avg),
          movingAvgSpeedKmh: Value(movingAvg),
          maxGpsSpeedKmh: Value(_maxGpsKmh),
          maxObdSpeedKmh: Value(_maxObdKmh),
          gapCount: Value(_gapCount),
          locationCount: Value(_locationCount),
          motionBatchCount: Value(_motionBatchCount),
          obdSampleCount: Value(_obdSampleCount),
          hasGps: Value(_hasGps),
          hasImu: Value(_hasImu),
          hasObd: Value(_hasObd),
          error: finalWrite && _storageError != null
              ? Value<String?>(_storageError)
              : const Value.absent(),
          updatedAtUtcMs: Value(now),
        ),
      );
    } catch (_) {
      _storageError = 'trip_write_failed';
    }
    // obdSampleCount is tracked on flush below; updated separately because the
    // count increments only when rows are actually committed.
  }

  Future<Trip?> stop() {
    if (_phase == RecordingPhase.idle) return Future.value(null);
    final existing = _stopFuture;
    if (existing != null) return existing;
    final future = _finishStop('completed');
    _stopFuture = future;
    future.whenComplete(() {
      if (identical(_stopFuture, future)) _stopFuture = null;
    });
    return future;
  }

  Future<Trip?> _finishStop(String finalStatus) async {
    final tripId = _tripId;
    if (tripId == null) {
      _phase = RecordingPhase.idle;
      _emit();
      return null;
    }
    _phase = RecordingPhase.stopping;
    _emit();
    _timer?.cancel();
    _timer = null;
    // Let an in-flight periodic flush complete before the final flush.
    final periodic = _periodicFuture;
    if (periodic != null) {
      try {
        await periodic;
      } catch (_) {}
    }
    await _locationSub?.cancel();
    _locationSub = null;
    await _motionSub?.cancel();
    _motionSub = null;
    try {
      await motion.stop();
    } catch (_) {}
    try {
      await background.stop();
    } catch (_) {}
    _backgroundActive = false;

    try {
      await _flushLocation();
      await _flushMotion(force: true);
      await _flushObd();
      await _updateTripRow(status: finalStatus, finalWrite: true);
    } catch (_) {
      _storageError = 'finalize_failed';
      try {
        await _updateTripRow(status: finalStatus, finalWrite: true);
      } catch (_) {}
    }
    Trip? trip;
    try {
      trip = await db.trip(tripId);
    } catch (_) {
      trip = null;
    }
    _resetAfterStop();
    return trip;
  }

  void _resetAfterStop() {
    _phase = RecordingPhase.idle;
    _tripId = null;
    _vehicleId = null;
    _startedAtUtcMs = null;
    _gpsHasFix = false;
    _gpsSpeedMps = null;
    _gpsAccuracyM = null;
    _lastMotionAtUtcMs = 0;
    _liveLong = null;
    _liveLat = null;
    _liveVert = null;
    _liveMag = null;
    _obdBound = _obdSession != null;
    _backgroundActive = false;
    _movingMs = 0;
    _stoppedMs = 0;
    _distanceM = 0;
    _locationCount = 0;
    _gapCount = 0;
    _motionBatchCount = 0;
    _obdSampleCount = 0;
    _pendingLocations.clear();
    _pendingObd.clear();
    _motionFrames.clear();
    _emit();
  }

  /// Marks trips left in `recording` by a killed process as interrupted and
  /// keeps their last periodic snapshot. Never fabricates missing data.
  Future<List<Trip>> recoverInterrupted() async {
    final rows = await db.recordingTrips();
    final recovered = <Trip>[];
    for (final row in rows) {
      if (_tripId == row.id) continue;
      final lastKnown = row.updatedAtUtcMs > row.startedAtUtcMs
          ? row.updatedAtUtcMs
          : row.startedAtUtcMs;
      await db.updateTrip(
        row.id,
        TripsCompanion(
          status: const Value('interrupted'),
          endedAtUtcMs: Value<int?>(lastKnown),
          error: Value<String?>(row.error ?? 'session_interrupted'),
          updatedAtUtcMs: Value(clock.nowUtcMs()),
        ),
      );
      final updated = await db.trip(row.id);
      if (updated != null) recovered.add(updated);
    }
    return recovered;
  }

  Future<void> dispose() async {
    _timer?.cancel();
    await _bgSub?.cancel();
    await _locationSub?.cancel();
    await _motionSub?.cancel();
    await _obdSub?.cancel();
    await _bgListen?.cancel();
    await _snapshots.close();
    await _stopRequests.close();
  }
}
