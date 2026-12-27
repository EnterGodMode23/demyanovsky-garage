import 'package:demyanovsky_garage/core/database/app_database.dart';
import 'package:demyanovsky_garage/core/location/location.dart';
import 'package:demyanovsky_garage/core/motion/motion.dart';
import 'package:demyanovsky_garage/core/obd/demo_obd.dart';
import 'package:demyanovsky_garage/core/obd/obd_session.dart';
import 'package:demyanovsky_garage/core/obd/pid.dart';
import 'package:demyanovsky_garage/core/recording/background.dart';
import 'package:demyanovsky_garage/core/recording/recording_service.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garage_obd_transport/garage_obd_transport.dart';

import 'support/fakes.dart';

const double _g = standardGravity;

typedef _Env = ({
  FakeClock clock,
  AppDatabase db,
  FakeLocationSource location,
  FakeMotionSource motion,
  FakeRecordingBackground background,
  RecordingService service,
  int vehicleId,
});

Future<_Env> _env({bool permissionGranted = true}) async {
  final clock = FakeClock();
  final db = AppDatabase(NativeDatabase.memory());
  final vehicleId = await db.insertVehicle(
    VehiclesCompanion.insert(
      name: 'Test car',
      make: 'BMW',
      model: '325i',
      year: 2005,
      engine: 'N52',
      transmission: 'AT',
      drivetrain: 'RWD',
      createdAtUtcMs: clock.utcMs,
    ),
  );
  final location = FakeLocationSource()..permissionGranted = permissionGranted;
  final motion = FakeMotionSource();
  final background = FakeRecordingBackground();
  final service = RecordingService(
    db: db,
    clock: clock,
    location: location,
    motion: motion,
    background: background,
  );
  addTearDown(() async {
    try {
      await service.stop();
    } catch (_) {}
    await service.dispose();
    await background.dispose();
    await location.dispose();
    await motion.dispose();
    await db.close();
  });
  return (
    clock: clock,
    db: db,
    location: location,
    motion: motion,
    background: background,
    service: service,
    vehicleId: vehicleId,
  );
}

LocationFix _fix(
  int ts, {
  double lat = 55.75,
  double accuracy = 4.5,
  double? speed = 10,
}) => LocationFix(
  lat: lat,
  lon: 37.62,
  accuracyM: accuracy,
  tsUtcMs: ts,
  monoUs: (ts % 100000) * 1000,
  speedMps: speed,
  speedFromGps: speed != null,
  source: 'gps',
);

MotionCalibration _calibration() => const MotionCalibration(
  direction: ForwardDirection.right,
  up: [0, 1, 0],
  forward: [1, 0, 0],
  right: [0, 0, 1],
  quality: 0.9,
  calibratedAtUtcMs: 123,
);

Future<void> _waitFor(
  bool Function() condition, {
  Duration timeout = const Duration(seconds: 4),
  String reason = 'condition',
}) async {
  final sw = Stopwatch()..start();
  while (!condition()) {
    if (sw.elapsed > timeout) fail('$reason not met within $timeout');
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

Future<ObdSession> _demoSession(FakeClock clock, {bool demo = true}) async {
  final responder = DemoObdResponder(clock: clock);
  final transport = MockObdTransport(
    latency: Duration.zero,
    responder: responder.respond,
    bondedDevices: const [
      BondedObdDevice(name: 'OBDII (демо)', address: 'DEMO-OBDII'),
    ],
  );
  final session = ObdSession(
    transport: transport,
    clock: clock,
    source: demo ? 'demo_obd' : 'obd',
    demo: demo,
  );
  await session.connect('DEMO-OBDII');
  return session;
}

void main() {
  test('a rejected location does not refresh old speed', () async {
    final e = await _env();
    await e.service.start(vehicleId: e.vehicleId, demo: false);
    e.location.emit(_fix(e.clock.utcMs));
    await _waitFor(() => e.service.currentSnapshot.gpsHasFix);
    e.clock.advance(const Duration(seconds: 8));
    e.location.emit(_fix(e.clock.utcMs, accuracy: 500));
    await _waitFor(() => e.service.currentSnapshot.gpsRejectedCount == 1);
    expect(e.service.currentSnapshot.gpsHasFix, isFalse);
    expect(e.service.currentSnapshot.gpsSpeedKmh, isNull);
  });

  test('a failed final update preserves previously saved GPS', () async {
    final e = await _env();
    final id = await e.service.start(vehicleId: e.vehicleId, demo: false);
    await e.db.customStatement(
      "CREATE TRIGGER reject_completion BEFORE UPDATE ON trips "
      "WHEN NEW.status = 'completed' BEGIN SELECT RAISE(FAIL, 'test'); END",
    );
    e.location.emit(_fix(e.clock.utcMs));
    await _waitFor(() => e.service.currentSnapshot.gpsHasFix);
    await expectLater(
      e.service.stop(),
      throwsA(
        isA<RecordingException>().having(
          (error) => error.code,
          'code',
          'finalize_failed',
        ),
      ),
    );
    expect(e.service.currentSnapshot.phase, RecordingPhase.idle);
    expect((await e.db.trip(id))!.status, 'recording');
    expect(await e.db.locationSamplesFor(id), hasLength(1));
  });

  group('RecordingService start/stop', () {
    test(
      'start is refused without location permission for real recording',
      () async {
        final e = await _env(permissionGranted: false);
        await expectLater(
          e.service.start(vehicleId: e.vehicleId, demo: false),
          throwsA(
            isA<RecordingException>().having(
              (x) => x.code,
              'code',
              'location_permission_denied',
            ),
          ),
        );
        expect(e.service.currentSnapshot.phase, RecordingPhase.idle);
        expect(e.service.isRecording, isFalse);
        expect(await e.db.recordingTrips(), isEmpty);
        expect(e.background.startCalls, 0);

        // A second start after granting permission must not stay stuck in "starting".
        e.location.permissionGranted = true;
        final id = await e.service.start(vehicleId: e.vehicleId, demo: false);
        expect(id, greaterThan(0));
        expect(e.service.isRecording, isTrue);
      },
    );

    test(
      'demo start skips permission, marks trip demo and stop finalizes it',
      () async {
        final e = await _env(permissionGranted: false);
        final id = await e.service.start(vehicleId: e.vehicleId, demo: true);
        expect(e.location.permissionCalls, 0);
        expect(e.motion.startCalls, 1);
        expect(e.motion.lastDemo, isTrue);
        expect(e.location.lastWatchDemo, isTrue);
        expect(e.background.startCalls, 1);
        expect(e.background.lastConnectedDevice, isFalse);

        var snap = e.service.currentSnapshot;
        expect(snap.phase, RecordingPhase.recording);
        expect(snap.tripId, id);
        expect(snap.vehicleId, e.vehicleId);
        expect(snap.demo, isTrue);
        expect(snap.backgroundActive, isTrue);
        expect(snap.backgroundWarning, isNull);

        // Double start while active is rejected.
        await expectLater(
          e.service.start(vehicleId: e.vehicleId, demo: true),
          throwsA(
            isA<RecordingException>().having(
              (x) => x.code,
              'code',
              'already_recording',
            ),
          ),
        );

        final trip = await e.service.stop();
        expect(trip, isNotNull);
        expect(trip!.id, id);
        expect(trip.status, 'completed');
        expect(trip.demo, isTrue);
        expect(trip.endedAtUtcMs, e.clock.utcMs);
        expect(e.motion.stopCalls, 1);
        expect(e.background.stopCalls, 1);

        snap = e.service.currentSnapshot;
        expect(snap.phase, RecordingPhase.idle);
        expect(snap.tripId, isNull);
        expect(snap.backgroundActive, isFalse);
        expect(snap.distanceM, 0);

        // Stopping an idle service is a harmless no-op.
        expect(await e.service.stop(), isNull);
      },
    );

    test('background start=false or a throwing platform bridge yields a warning, not a failure', () async {
      final e = await _env();
      e.background.startResult = false;
      await e.service.start(vehicleId: e.vehicleId, demo: true);
      var snap = e.service.currentSnapshot;
      expect(snap.phase, RecordingPhase.recording);
      expect(snap.backgroundActive, isFalse);
      expect(snap.backgroundWarning, contains('недоступна'));
      await e.service.stop();

      e.background.startResult = true;
      e.background.failStart = true;
      await e.service.start(vehicleId: e.vehicleId, demo: true);
      snap = e.service.currentSnapshot;
      expect(snap.phase, RecordingPhase.recording);
      expect(snap.backgroundActive, isFalse);
      expect(
        snap.backgroundWarning,
        contains('Не удалось запустить фоновую службу'),
      );
      // Failure warning is cleared by the next normal start.
      await e.service.stop();
      e.background.failStart = false;
      await e.service.start(vehicleId: e.vehicleId, demo: true);
      expect(e.service.currentSnapshot.backgroundWarning, isNull);
      expect(e.service.currentSnapshot.backgroundActive, isTrue);
    });

    test(
      'notification stop event is forwarded exactly once per event',
      () async {
        final e = await _env();
        final events = <void>[];
        final sub = e.service.stopRequests.listen(events.add);
        addTearDown(sub.cancel);

        e.background.emitStopFromNotification();
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(events, hasLength(1));

        e.background.emitStopFromNotification();
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(events, hasLength(2));
      },
    );

    test('stop during recording awaits in-flight periodic flush and persists everything', () async {
      final e = await _env();
      final id = await e.service.start(vehicleId: e.vehicleId, demo: false);
      // Let at least one real periodic tick run against the fake clock.
      await Future<void>.delayed(const Duration(milliseconds: 650));
      expect(e.service.isRecording, isTrue);
      final trip = await e.service.stop();
      expect(trip?.id, id);
      expect(trip?.status, 'completed');
    });
  });

  group('RecordingService GPS', () {
    test('accepts a drive, rejects bad fixes and aggregates distance/speed/time', () async {
      final e = await _env();
      final id = await e.service.start(vehicleId: e.vehicleId, demo: false);
      final base = e.clock.utcMs;
      for (var i = 0; i < 4; i++) {
        final t = base + 1000 + i * 1000;
        e.clock.utcMs = t;
        e.location.emit(_fix(t, lat: 55.75 + i * 0.0001));
        await Future<void>.delayed(Duration.zero);
      }
      var snap = e.service.currentSnapshot;
      expect(snap.phase, RecordingPhase.recording);
      expect(snap.locationCount, 4);
      expect(snap.gapCount, 0);
      expect(snap.distanceM, closeTo(3 * 11.1, 0.5));
      expect(snap.movingMs, 3000);
      expect(snap.stoppedMs, 0);
      expect(snap.gpsHasFix, isTrue);
      expect(snap.gpsSpeedKmh, closeTo(36, 1e-6));
      expect(snap.gpsSpeedFromGps, isTrue);
      expect(snap.gpsAccuracyM, 4.5);

      // A poor-accuracy, jump and out-of-order point are rejected and counted.
      final bad = base + 5000;
      e.clock.utcMs = bad;
      e.location.emit(_fix(bad, accuracy: 500, lat: 55.7503));
      e.location.emit(_fix(bad, lat: 56.0));
      e.location.emit(_fix(bad - 1000, lat: 55.7504));
      await Future<void>.delayed(Duration.zero);
      snap = e.service.currentSnapshot;
      expect(snap.locationCount, 4);
      expect(snap.gpsRejectedCount, 3);
      expect(snap.distanceM, closeTo(3 * 11.1, 0.5));

      final trip = await e.service.stop();
      expect(trip, isNotNull);
      expect(trip!.status, 'completed');
      expect(trip.locationCount, 4);
      expect(trip.hasGps, isTrue);
      expect(trip.hasImu, isFalse);
      expect(trip.hasObd, isFalse);
      expect(trip.distanceM, closeTo(3 * 11.1, 0.5));
      expect(trip.movingMs, 3000);
      expect(trip.stoppedMs, 0);
      expect(trip.maxGpsSpeedKmh, closeTo(36, 1e-6));
      expect(trip.avgSpeedKmh, closeTo(trip.distanceM / 3 * 3.6, 1e-6));
      expect(trip.movingAvgSpeedKmh, closeTo(trip.distanceM / 3 * 3.6, 1e-6));
      expect(trip.demo, isFalse);

      final rows = await e.db.locationSamplesFor(id);
      expect(rows, hasLength(4));
      expect(rows.every((r) => r.accepted), isTrue);
      expect(rows.every((r) => r.rejectReason == null), isTrue);
      expect(rows.every((r) => r.source == 'gps' && !r.demo), isTrue);
      expect(rows.map((r) => r.tsUtcMs).toList(), [
        base + 1000,
        base + 2000,
        base + 3000,
        base + 4000,
      ]);
      expect(rows.map((r) => r.segment).toSet(), {0});
      expect(rows.first.distanceDeltaM, 0);
      expect(rows.last.distanceDeltaM, closeTo(11.1, 0.2));
      expect(
        rows.map((r) => r.distanceDeltaM).reduce((a, b) => a + b),
        closeTo(trip.distanceM, 1e-9),
      );
    });

    test('derives fallback speed only when GNSS speed is missing, marked speedFromGps=false', () async {
      final e = await _env();
      final id = await e.service.start(vehicleId: e.vehicleId, demo: false);
      final base = e.clock.utcMs;
      e.clock.utcMs = base + 1000;
      e.location.emit(_fix(base + 1000, lat: 55.75, speed: null));
      e.clock.utcMs = base + 2000;
      e.location.emit(_fix(base + 2000, lat: 55.7501, speed: null));
      await Future<void>.delayed(Duration.zero);

      final snap = e.service.currentSnapshot;
      expect(snap.gpsSpeedFromGps, isFalse);
      expect(snap.gpsSpeedKmh, closeTo(11.1 * 3.6, 0.5));
      expect(snap.movingMs, 1000);

      // A fix with real GNSS speed takes precedence.
      e.clock.utcMs = base + 3000;
      e.location.emit(_fix(base + 3000, lat: 55.7502, speed: 12));
      await Future<void>.delayed(Duration.zero);
      expect(e.service.currentSnapshot.gpsSpeedFromGps, isTrue);
      expect(e.service.currentSnapshot.gpsSpeedKmh, closeTo(43.2, 1e-6));

      await e.service.stop();
      final rows = await e.db.locationSamplesFor(id);
      expect(rows, hasLength(3));
      expect(rows[0].speedMps, isNull);
      expect(rows[1].speedMps, closeTo(11.1, 0.5));
      expect(rows[1].speedFromGps, isFalse);
      expect(rows[2].speedMps, 12);
      expect(rows[2].speedFromGps, isTrue);
      expect(e.service.currentSnapshot.gpsSpeedKmh, isNull);
    });
  });

  group('RecordingService IMU + calibration', () {
    test(
      'packs motion into a calibrated batch and keeps it labelled as real IMU',
      () async {
        final e = await _env();
        await e.service.setCalibration(_calibration());
        expect(e.service.calibration?.quality, 0.9);
        expect(await e.db.getSetting('motion_calibration'), isNotNull);

        final id = await e.service.start(vehicleId: e.vehicleId, demo: false);
        final base = e.clock.utcMs;
        for (var j = 0; j < 3; j++) {
          final t = base + 1000 + j * 1000;
          e.clock.utcMs = t;
          e.clock.monoUs = 1000 + j * 1000000;
          e.motion.emit(
            MotionFrame(
              tsUtcMs: t,
              monoUs: e.clock.monoUs,
              rawAccel: const [0, _g, 0],
              // Device axes: x=forward, y=up, z=right. The service rotates
              // linear acceleration into car slots [L, R, U] before storing.
              linearAccel: j == 1 ? [-0.2 * _g, 0, 0.1 * _g] : [0.3 * _g, 0, 0],
            ),
          );
          await Future<void>.delayed(Duration.zero);
        }
        var snap = e.service.currentSnapshot;
        expect(snap.imuAvailable, isTrue);
        expect(snap.motionCalibrated, isTrue);
        expect(snap.longitudinalG, closeTo(0.3, 1e-6));
        expect(snap.lateralG, closeTo(0, 1e-6));
        expect(snap.verticalG, closeTo(0, 1e-6));
        expect(snap.magnitudeG, closeTo(0.3, 1e-6));

        final trip = await e.service.stop();
        expect(trip, isNotNull);
        expect(trip!.status, 'completed');
        expect(trip.hasImu, isTrue);
        expect(trip.hasGps, isFalse);
        expect(trip.motionBatchCount, 1);
        expect(trip.hasObd, isFalse);

        final batches = await e.db.motionBatchesFor(id);
        expect(batches, hasLength(1));
        final b = batches.single;
        expect(b.frameCount, 3);
        expect(b.durationMs, 2000);
        expect(b.startUtcMs, base + 1000);
        expect(b.hasAccel, isTrue);
        expect(b.hasLinear, isTrue);
        expect(b.hasGyro, isFalse);
        expect(b.calibrated, isTrue);
        expect(b.calibrationQuality, 0.9);
        expect(b.maxLongitudinalG, closeTo(0.3, 1e-6));
        expect(b.minLongitudinalG, closeTo(-0.2, 1e-6));
        expect(b.maxLateralAbsG, closeTo(0.1, 1e-6));
        expect(b.maxMagnitudeG, closeTo(0.3, 1e-6));
        expect(b.nominalHz, 2); // 3 frames over 2 s
        expect(b.source, 'imu');
        expect(b.demo, isFalse);
        expect(b.packedData.length, 3 * motionBytesPerFrame);

        // The stored calibration survives a fresh service instance.
        final restarted = RecordingService(
          db: e.db,
          clock: e.clock,
          location: e.location,
          motion: e.motion,
          background: e.background,
        );
        addTearDown(restarted.dispose);
        await restarted.initialize();
        expect(restarted.calibration?.quality, 0.9);
        expect(restarted.currentSnapshot.motionCalibrated, isTrue);
      },
    );

    test('uncalibrated motion is stored without car-axis peaks and resetCalibration persists', () async {
      final e = await _env();
      final id = await e.service.start(vehicleId: e.vehicleId, demo: true);
      final base = e.clock.utcMs;
      e.clock.utcMs = base + 1000;
      e.motion.emit(
        MotionFrame(
          tsUtcMs: base + 1000,
          monoUs: 5000,
          rawAccel: const [3, 4, 0],
          linearAccel: const [3, 4, 0],
        ),
      );
      await Future<void>.delayed(Duration.zero);
      final snap = e.service.currentSnapshot;
      expect(snap.imuAvailable, isTrue);
      expect(snap.motionCalibrated, isFalse);
      expect(snap.magnitudeG, closeTo(5 / _g, 1e-6));
      expect(snap.longitudinalG, isNull);
      expect(snap.lateralG, isNull);

      final trip = await e.service.stop();
      expect(trip?.hasImu, isTrue);
      final b = (await e.db.motionBatchesFor(id)).single;
      expect(b.calibrated, isFalse);
      expect(b.calibrationQuality, isNull);
      expect(b.maxLongitudinalG, isNull);
      expect(b.minLongitudinalG, isNull);
      expect(b.maxLateralAbsG, isNull);
      expect(b.maxMagnitudeG, closeTo(5 / _g, 1e-6));
      expect(b.source, 'demo_imu');
      expect(b.demo, isTrue);

      await e.service.setCalibration(_calibration());
      expect(e.service.calibration, isNotNull);
      await e.service.resetCalibration();
      expect(e.service.calibration, isNull);
      expect(await e.db.getSetting('motion_calibration'), isNull);
    });

    test('loadCalibration tolerates a corrupt stored value', () async {
      final e = await _env();
      await e.db.setSetting('motion_calibration', '{broken json');
      await e.service.initialize();
      expect(e.service.calibration, isNull);
      await e.db.setSetting('motion_calibration', '[]');
      await e.service.initialize();
      expect(e.service.calibration, isNull);
    });
  });

  group('RecordingService full stack with explicit demo OBD', () {
    test(
      'persists GPS, calibrated IMU and OBD rows and upgrades foreground type',
      () async {
        final e = await _env();
        await e.service.setCalibration(_calibration());
        final id = await e.service.start(vehicleId: e.vehicleId, demo: false);

        final base = e.clock.utcMs;
        for (var i = 0; i < 3; i++) {
          final t = base + 1000 + i * 1000;
          e.clock.utcMs = t;
          e.location.emit(_fix(t, lat: 55.75 + i * 0.0001));
          e.clock.monoUs = 1000 + i * 1000000;
          e.motion.emit(
            MotionFrame(
              tsUtcMs: t,
              monoUs: e.clock.monoUs,
              rawAccel: const [0, _g, 0],
              linearAccel: [0.25 * _g, 0, 0],
            ),
          );
          await Future<void>.delayed(Duration.zero);
        }

        final session = await _demoSession(e.clock, demo: false);
        addTearDown(() async {
          await session.stopPolling();
          await session.dispose();
        });
        // Advance the demo clock to the moving part of the synthetic drive
        // cycle so the synthetic speed PID is above zero.
        e.clock.advance(const Duration(seconds: 30));
        final readings = <PidReading>[];
        final sub = session.readings.listen(readings.add);
        addTearDown(sub.cancel);

        e.service.attachObdSession(session);
        expect(e.service.attachedObdSession, same(session));
        expect(e.service.currentSnapshot.obdBound, isTrue);
        await _waitFor(
          () => e.background.startCalls == 2,
          reason: 'connectedDevice upgrade start',
        );
        expect(e.background.lastConnectedDevice, isTrue);

        session.startPolling();
        await _waitFor(
          () => readings.any(
            (r) =>
                r.status == PidStatus.valid &&
                r.pid == '010D' &&
                r.value != null,
          ),
          reason: 'speed PID reading',
        );
        await session.stopPolling();

        final trip = await e.service.stop();
        expect(trip, isNotNull);
        expect(trip!.status, 'completed');
        expect(trip.hasGps, isTrue);
        expect(trip.hasImu, isTrue);
        expect(trip.hasObd, isTrue);
        expect(trip.locationCount, 3);
        expect(trip.motionBatchCount, 1);
        expect(trip.obdSampleCount, greaterThan(0));
        expect(trip.maxObdSpeedKmh, greaterThan(0));
        expect(trip.demo, isFalse);

        final locations = await e.db.locationSamplesFor(id);
        expect(locations, hasLength(3));
        final motion = await e.db.motionBatchesFor(id);
        expect(motion, hasLength(1));
        expect(motion.single.calibrated, isTrue);
        final obd = await e.db.obdSamplesFor(id);
        expect(obd, isNotEmpty);
        expect(obd.every((r) => !r.demo && r.source == 'obd'), isTrue);
        expect(obd.map((r) => r.pid), contains('010D'));
        expect(obd.every((r) => r.quality == 'valid'), isTrue);
        expect(e.service.currentSnapshot.obdBound, isTrue);

        // Detaching OBD does not disturb GPS/IMU availability.
        e.service.attachObdSession(null);
        expect(e.service.currentSnapshot.obdBound, isFalse);
        expect(e.service.attachedObdSession, isNull);
        expect(e.service.currentSnapshot.phase, RecordingPhase.idle);
      },
    );

    test('attachObdSession upgrades only while actively recording and ignores detach when idle', () async {
      final e = await _env();
      final idleSession = ObdSession(
        transport: MockObdTransport(latency: Duration.zero),
        clock: e.clock,
      );
      addTearDown(idleSession.dispose);
      e.service.attachObdSession(idleSession);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(e.background.startCalls, 0);
      expect(e.service.currentSnapshot.obdBound, isTrue);
      e.service.attachObdSession(null);
      expect(e.service.currentSnapshot.obdBound, isFalse);
      expect(e.background.startCalls, 0);
    });
  });

  group('RecordingService recovery', () {
    test('marks other recording trips interrupted, preserves data and skips the active own trip', () async {
      final e = await _env();
      final now = e.clock.utcMs;
      final staleId = await e.db.insertTrip(
        TripsCompanion.insert(
          vehicleId: e.vehicleId,
          startedAtUtcMs: now - 60000,
          status: 'recording',
          updatedAtUtcMs: now - 30000,
        ),
      );
      final neverUpdatedId = await e.db.insertTrip(
        TripsCompanion.insert(
          vehicleId: e.vehicleId,
          startedAtUtcMs: now - 20000,
          status: 'recording',
          error: const Value('prior_error'),
          updatedAtUtcMs: now - 20000,
        ),
      );
      final doneId = await e.db.insertTrip(
        TripsCompanion.insert(
          vehicleId: e.vehicleId,
          startedAtUtcMs: now - 90000,
          endedAtUtcMs: Value(now - 80000),
          status: 'completed',
          updatedAtUtcMs: now - 80000,
        ),
      );
      final ownId = await e.service.start(vehicleId: e.vehicleId, demo: true);

      final recovered = await e.service.recoverInterrupted();
      expect(recovered.map((t) => t.id).toSet(), {staleId, neverUpdatedId});
      expect(recovered.map((t) => t.id), isNot(contains(ownId)));
      expect(recovered.map((t) => t.id), isNot(contains(doneId)));

      final stale = await e.db.trip(staleId);
      expect(stale!.status, 'interrupted');
      expect(stale.endedAtUtcMs, now - 30000);
      expect(stale.error, 'session_interrupted');

      final never = await e.db.trip(neverUpdatedId);
      expect(never!.status, 'interrupted');
      expect(never.endedAtUtcMs, now - 20000);
      expect(never.error, 'prior_error');

      final done = await e.db.trip(doneId);
      expect(done!.status, 'completed');
      expect((await e.db.trip(ownId))!.status, 'recording');

      // The active recording keeps running after recovery.
      final ownTrip = await e.service.stop();
      expect(ownTrip!.status, 'completed');
      expect(await e.service.recoverInterrupted(), isEmpty);
    });
  });
}
