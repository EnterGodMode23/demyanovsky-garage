import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:demyanovsky_garage/core/motion/motion.dart';
import 'package:demyanovsky_garage/core/motion/motion_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sensors_plus/sensors_plus.dart';

const _g = standardGravity;

class _Sensors extends SensorsPlatform {
  final raw = StreamController<AccelerometerEvent>.broadcast();
  final linear = StreamController<UserAccelerometerEvent>.broadcast();
  final gyro = StreamController<GyroscopeEvent>.broadcast();

  @override
  Stream<AccelerometerEvent> accelerometerEventStream({
    Duration samplingPeriod = SensorInterval.normalInterval,
  }) => raw.stream;

  @override
  Stream<UserAccelerometerEvent> userAccelerometerEventStream({
    Duration samplingPeriod = SensorInterval.normalInterval,
  }) => linear.stream;

  @override
  Stream<GyroscopeEvent> gyroscopeEventStream({
    Duration samplingPeriod = SensorInterval.normalInterval,
  }) => gyro.stream;
}

MotionCalibration _cal({
  ForwardDirection direction = ForwardDirection.right,
  double quality = 0.9,
  int at = 123,
}) => MotionCalibration(
  direction: direction,
  up: const [0, 1, 0],
  forward: const [1, 0, 0],
  right: const [0, 0, 1],
  quality: quality,
  calibratedAtUtcMs: at,
);

MotionBatchData _batch(
  List<MotionFrame> frames, {
  int startUtcMs = 1000,
  bool calibrated = true,
  bool hasLinear = true,
  bool demo = false,
}) => MotionBatchData(
  startUtcMs: startUtcMs,
  startMonoUs: 0,
  durationMs: frames.length <= 1 ? 0 : frames.length * 1000,
  frameCount: frames.length,
  packed: MotionPacker.pack(frames),
  calibrated: calibrated,
  hasAccel: frames.any((f) => f.rawAccel != null),
  hasLinear: hasLinear,
  hasGyro: frames.any((f) => f.gyro != null),
  demo: demo,
);

void main() {
  test('device IMU owns all three subscriptions through restart', () async {
    final original = SensorsPlatform.instance;
    final sensors = _Sensors();
    SensorsPlatform.instance = sensors;
    final motion = DeviceMotionSource();
    addTearDown(() async {
      await motion.stop();
      SensorsPlatform.instance = original;
      await sensors.raw.close();
      await sensors.linear.close();
      await sensors.gyro.close();
    });

    await motion.start();
    expect(sensors.raw.hasListener, isTrue);
    expect(sensors.linear.hasListener, isTrue);
    expect(sensors.gyro.hasListener, isTrue);

    await Future.wait([motion.stop(), motion.start(), motion.stop()]);
    expect(motion.isRunning, isFalse);
    expect(sensors.raw.hasListener, isFalse);
    expect(sensors.linear.hasListener, isFalse);
    expect(sensors.gyro.hasListener, isFalse);
  });

  group('MotionCalibrationCollector', () {
    List<List<double>> flat([
      int n = 20,
      List<double> v = const [0, 9.81, 0],
    ]) => List<List<double>>.generate(n, (_) => List<double>.of(v));

    test('is not ready before enough still samples', () {
      final c = MotionCalibrationCollector(minSamples: 15);
      expect(c.isStationary, isFalse);
      expect(c.build(ForwardDirection.right, nowUtcMs: 1), isNull);
      expect(c.stabilityScore, 0);
      for (final s in flat(14)) {
        c.add(s);
      }
      expect(c.isStationary, isFalse);
      c.add([0, 9.81, 0]);
      expect(c.sampleCount, 15);
      expect(c.isStationary, isTrue);
      expect(c.isReady, isTrue);
      expect(c.meanMagnitude, closeTo(9.81, 1e-9));
      expect(c.stabilityScore, closeTo(1, 0.01));
    });

    test('rejects noisy samples and wrong gravity magnitude', () {
      final noisy = MotionCalibrationCollector(minSamples: 10, maxStd: 0.65);
      for (var i = 0; i < 20; i++) {
        noisy.add(i.isEven ? [0, 12, 0] : [0, 7, 0]);
      }
      expect(noisy.isStationary, isFalse);
      expect(noisy.build(ForwardDirection.right, nowUtcMs: 1), isNull);

      final freeFall = MotionCalibrationCollector(minSamples: 10);
      for (final s in flat(12, [0, 2.0, 0])) {
        freeFall.add(s);
      }
      expect(freeFall.meanMagnitude, 2.0);
      expect(freeFall.isStationary, isFalse);
    });

    test('ignores malformed or non-finite samples and caps history at 300', () {
      final c = MotionCalibrationCollector();
      c.add([1, 2]);
      c.add([double.nan, 9.8, 0]);
      c.add([0, double.infinity, 0]);
      expect(c.sampleCount, 0);
      for (final s in flat(310)) {
        c.add(s);
      }
      expect(c.sampleCount, 300);
    });

    test('derives an orthonormal car basis for a flat phone', () {
      final c = MotionCalibrationCollector();
      for (final s in flat(20)) {
        c.add(s);
      }
      final cal = c.build(ForwardDirection.right, nowUtcMs: 777)!;
      expect(cal.calibratedAtUtcMs, 777);
      expect(cal.direction, ForwardDirection.right);
      expect(cal.up, [0, 1, 0]);
      expect(cal.forward[0], closeTo(1, 1e-9));
      expect(cal.forward[1], closeTo(0, 1e-9));
      expect(cal.forward[2], closeTo(0, 1e-9));
      expect(cal.right[2], closeTo(1, 1e-9));
      expect(cal.quality, greaterThan(0.9));
      expect(cal.quality, lessThanOrEqualTo(1.0));
    });

    test('parallel direction choice yields no yaw reference', () {
      final c = MotionCalibrationCollector();
      for (final s in flat(20)) {
        c.add(s);
      }
      // "top" and "bottom" of a flat phone are parallel to gravity.
      expect(c.build(ForwardDirection.top, nowUtcMs: 1), isNull);
      expect(c.build(ForwardDirection.bottom, nowUtcMs: 1), isNull);
      expect(
        c.build(ForwardDirection.left, nowUtcMs: 1)!.forward[0],
        closeTo(-1, 1e-9),
      );
    });

    test(
      'handles a tilted phone with an orthonormal basis aligned to gravity',
      () {
        final c = MotionCalibrationCollector();
        const mag = 9.81;
        final tilted = [0.0, mag * 0.70710678, mag * 0.70710678];
        for (final s in flat(20, tilted)) {
          c.add(s);
        }
        expect(c.isStationary, isTrue);
        final cal = c.build(ForwardDirection.top, nowUtcMs: 5)!;
        void expectUnit(List<double> v) {
          final len = v[0] * v[0] + v[1] * v[1] + v[2] * v[2];
          expect(len, closeTo(1, 1e-9));
        }

        double dot(List<double> a, List<double> b) =>
            a[0] * b[0] + a[1] * b[1] + a[2] * b[2];

        expectUnit(cal.up);
        expectUnit(cal.forward);
        expectUnit(cal.right);
        expect(cal.up[1], closeTo(0.70710678, 1e-6));
        expect(cal.up[2], closeTo(0.70710678, 1e-6));
        expect(dot(cal.up, cal.forward), closeTo(0, 1e-9));
        expect(dot(cal.up, cal.right), closeTo(0, 1e-9));
        expect(dot(cal.forward, cal.right), closeTo(0, 1e-9));
        // Forward has a positive projection on the chosen "top" axis.
        expect(cal.forward[1], greaterThan(0));
        expect(cal.quality, closeTo(0.70710678, 0.01));
      },
    );

    test('clear drops samples', () {
      final c = MotionCalibrationCollector();
      for (final s in flat(20)) {
        c.add(s);
      }
      c.clear();
      expect(c.sampleCount, 0);
      expect(c.isStationary, isFalse);
    });

    test('calibration JSON roundtrip and malformed rejection', () {
      final cal = _cal(quality: 0.75, at: 999);
      final decoded = MotionCalibration.fromJson(cal.toJson())!;
      expect(decoded.direction, ForwardDirection.right);
      expect(decoded.up, [0, 1, 0]);
      expect(decoded.forward, [1, 0, 0]);
      expect(decoded.right, [0, 0, 1]);
      expect(decoded.quality, 0.75);
      expect(decoded.calibratedAtUtcMs, 999);

      expect(MotionCalibration.fromJson(null), isNull);
      expect(MotionCalibration.fromJson({'direction': 'nope'}), isNull);
      expect(MotionCalibration.fromJson({'direction': 'right'}), isNull);
    });
  });

  group('MotionProcessor', () {
    test('uncalibrated processing reports magnitude but no car axes', () {
      final p = MotionProcessor();
      final processed = p.process(
        const MotionFrame(tsUtcMs: 1, monoUs: 1, linearAccel: [3, 4, 0]),
      );
      expect(processed.magnitudeG, closeTo(5 / _g, 1e-9));
      expect(processed.calibrated, isFalse);
      expect(processed.longitudinalG, isNull);
      expect(processed.carLinearMps2, isNull);

      final missing = p.process(const MotionFrame(tsUtcMs: 1, monoUs: 1));
      expect(missing.magnitudeG, 0);
      expect(missing.calibrated, isFalse);
    });

    test('calibrated processing projects linear acceleration into L/R/U', () {
      final p = MotionProcessor(calibration: _cal());
      final processed = p.process(
        const MotionFrame(tsUtcMs: 1, monoUs: 1, linearAccel: [_g, 0, -_g]),
      );
      expect(processed.calibrated, isTrue);
      expect(processed.longitudinalG, closeTo(1, 1e-9));
      expect(processed.lateralG, closeTo(-1, 1e-9));
      expect(processed.verticalG, closeTo(0, 1e-9));
      expect(processed.magnitudeG, closeTo(1.41421356, 1e-6));
      expect(processed.carLinearMps2, [
        closeTo(_g, 1e-9),
        closeTo(-_g, 1e-9),
        closeTo(0, 1e-9),
      ]);
    });

    test(
      'applyCalibration rewrites linear slots and preserves raw and gyro',
      () {
        final p = MotionProcessor(calibration: _cal());
        const raw = [0.1, 0.2, 0.3];
        const gyro = [0.4, 0.5, 0.6];
        const frame = MotionFrame(
          tsUtcMs: 10,
          monoUs: 20,
          rawAccel: [0, 9.81, 0],
          linearAccel: [1, 2, 3],
          gyro: gyro,
        );
        final out = p.applyCalibration(frame);
        expect(out.tsUtcMs, 10);
        expect(out.monoUs, 20);
        expect(out.rawAccel, [0, 9.81, 0]);
        expect(out.gyro, gyro);
        expect(out.linearAccel![0], closeTo(1, 1e-9));
        expect(out.linearAccel![1], closeTo(3, 1e-9));
        expect(out.linearAccel![2], closeTo(2, 1e-9));
        // Original frame is not mutated.
        expect(frame.linearAccel, [1, 2, 3]);
        // Raw sample preserved too.
        expect(
          p
              .applyCalibration(
                const MotionFrame(tsUtcMs: 1, monoUs: 1, rawAccel: raw),
              )
              .rawAccel,
          raw,
        );
      },
    );

    test('applyCalibration is a no-op without calibration or linear data', () {
      final uncal = MotionProcessor();
      const f = MotionFrame(tsUtcMs: 1, monoUs: 1, linearAccel: [1, 2, 3]);
      expect(identical(uncal.applyCalibration(f), f), isTrue);

      final cal = MotionProcessor(calibration: _cal());
      const noLinear = MotionFrame(
        tsUtcMs: 1,
        monoUs: 1,
        rawAccel: [0, 9.8, 0],
      );
      expect(identical(cal.applyCalibration(noLinear), noLinear), isTrue);
    });
  });

  group('MotionPacker', () {
    test('packs 9 float32 values per frame and unpacks approximate values', () {
      final frames = [
        const MotionFrame(
          tsUtcMs: 1000,
          monoUs: 10,
          rawAccel: [0.5, 9.75, -0.25],
          linearAccel: [1.25, -2.5, 0.125],
          gyro: [0.01, -0.02, 0.03],
        ),
        const MotionFrame(tsUtcMs: 1100, monoUs: 110),
        const MotionFrame(
          tsUtcMs: 1300,
          monoUs: 310,
          linearAccel: [-1, 0.5, 0],
        ),
      ];
      final packed = MotionPacker.pack(frames);
      expect(packed.length, 3 * motionBytesPerFrame);
      expect(motionBytesPerFrame, 36);

      final unpacked = MotionPacker.unpack(
        packed,
        startUtcMs: 1000,
        startMonoUs: 10,
        durationMs: 400,
      );
      expect(unpacked, hasLength(3));
      final f0 = unpacked[0];
      expect(f0.rawAccel![0], closeTo(0.5, 1e-6));
      expect(f0.rawAccel![1], closeTo(9.75, 1e-5));
      expect(f0.rawAccel![2], closeTo(-0.25, 1e-6));
      expect(f0.linearAccel![0], closeTo(1.25, 1e-6));
      expect(f0.linearAccel![1], closeTo(-2.5, 1e-6));
      expect(f0.linearAccel![2], closeTo(0.125, 1e-6));
      expect(f0.gyro![0], closeTo(0.01, 1e-7));
      expect(f0.gyro![1], closeTo(-0.02, 1e-7));
      expect(f0.gyro![2], closeTo(0.03, 1e-7));

      // Missing vectors are zero-filled on unpack; flags tell what is real.
      expect(unpacked[1].rawAccel, [0, 0, 0]);
      expect(unpacked[2].linearAccel![0], closeTo(-1, 1e-6));

      // Timestamps are interpolated within the batch.
      expect(unpacked.map((f) => f.tsUtcMs), [1000, 1133, 1266]);
      expect(unpacked.map((f) => f.monoUs), [10, 200010, 400010]);
    });

    test('single-frame and empty edge cases', () {
      final one = MotionPacker.unpack(
        MotionPacker.pack(const [
          MotionFrame(tsUtcMs: 5, monoUs: 7, rawAccel: [1, 2, 3]),
        ]),
        startUtcMs: 5,
        startMonoUs: 7,
        durationMs: 80,
      );
      expect(one, hasLength(1));
      expect(one.single.tsUtcMs, 5);
      expect(one.single.monoUs, 7);

      expect(
        MotionPacker.unpack(Uint8List(0), startUtcMs: 1, startMonoUs: 1),
        isEmpty,
      );
      // Trailing partial frame bytes are ignored.
      final partial = Uint8List(motionBytesPerFrame + 5);
      expect(
        MotionPacker.unpack(partial, startUtcMs: 1, startMonoUs: 1),
        hasLength(1),
      );
    });
  });

  group('summarizeMotionFrames', () {
    test('uncalibrated summary exposes only magnitude', () {
      final peaks = summarizeMotionFrames(const [
        MotionFrame(tsUtcMs: 1, monoUs: 1, linearAccel: [3, 4, 0]),
        MotionFrame(tsUtcMs: 2, monoUs: 1, linearAccel: [_g, 0, 0]),
        MotionFrame(tsUtcMs: 3, monoUs: 1),
      ], calibrated: false);
      expect(peaks.maxMagnitudeG, closeTo(1, 1e-9));
      expect(peaks.maxLongitudinalG, isNull);
      expect(peaks.minLongitudinalG, isNull);
      expect(peaks.maxLateralAbsG, isNull);
    });

    test('calibrated summary uses L/R/U slots for peaks', () {
      final peaks = summarizeMotionFrames(const [
        MotionFrame(tsUtcMs: 1, monoUs: 1, linearAccel: [_g, -2 * _g, 0]),
        MotionFrame(
          tsUtcMs: 2,
          monoUs: 1,
          linearAccel: [-0.5 * _g, 0.1 * _g, 0],
        ),
        MotionFrame(tsUtcMs: 3, monoUs: 1, linearAccel: [2 * _g, 0, 0]),
      ], calibrated: true);
      expect(peaks.maxLongitudinalG, closeTo(2, 1e-9));
      expect(peaks.minLongitudinalG, closeTo(-0.5, 1e-9));
      expect(peaks.maxLateralAbsG, closeTo(2, 1e-9));
      expect(peaks.maxMagnitudeG, closeTo(math.sqrt(5), 1e-9));
    });

    test('no linear data returns all nulls including magnitude', () {
      final peaks = summarizeMotionFrames(const [], calibrated: true);
      expect(peaks.maxLongitudinalG, isNull);
      expect(peaks.minLongitudinalG, isNull);
      expect(peaks.maxLateralAbsG, isNull);
      expect(peaks.maxMagnitudeG, isNull);
    });
  });

  group('MotionAnalyzer', () {
    MotionBatchData eventBatch(int startUtc) => _batch([
      MotionFrame(tsUtcMs: startUtc, monoUs: 0, linearAccel: [0.30 * _g, 0, 0]),
      MotionFrame(
        tsUtcMs: startUtc + 1000,
        monoUs: 0,
        linearAccel: [0.40 * _g, 0, 0],
      ),
      MotionFrame(
        tsUtcMs: startUtc + 2000,
        monoUs: 0,
        linearAccel: [-0.50 * _g, 0, 0],
      ),
      MotionFrame(
        tsUtcMs: startUtc + 3000,
        monoUs: 0,
        linearAccel: [0, 0.35 * _g, 0],
      ),
    ], startUtcMs: startUtc);

    test(
      'detects acceleration, braking and cornering with per-kind cooldown',
      () {
        final estimate = MotionAnalyzer.estimate([eventBatch(1000)]);
        expect(estimate.calibrated, isTrue);
        expect(estimate.events.map((e) => e.kind), [
          MotionEventKind.acceleration,
          MotionEventKind.braking,
          MotionEventKind.cornering,
        ]);
        expect(estimate.events.map((e) => e.tsUtcMs), [1000, 3000, 4000]);
        expect(estimate.events[0].valueG, closeTo(0.30, 1e-5));
        expect(estimate.events[1].valueG, closeTo(-0.50, 1e-5));
        expect(estimate.events[2].valueG, closeTo(0.35, 1e-5));
        expect(estimate.events.map((e) => e.durationMs), [1000, 1000, 1000]);
      },
    );

    test(
      'uncalibrated frames never emit events and cooldown spans batches',
      () {
        final uncal = _batch([
          const MotionFrame(tsUtcMs: 1000, monoUs: 0, linearAccel: [3, 3, 0]),
        ], calibrated: false);
        final first = MotionAnalyzer.estimate([uncal]);
        expect(first.calibrated, isFalse);
        expect(first.events, isEmpty);

        final batch1 = eventBatch(1000);
        final batch2 = _batch([
          const MotionFrame(
            tsUtcMs: 2500,
            monoUs: 0,
            linearAccel: [0.3 * _g, 0, 0],
          ),
        ], startUtcMs: 2500);
        final mixed = MotionAnalyzer.estimate([batch1, batch2]);
        expect(mixed.calibrated, isTrue);
        // 2500 - 1000 = 1500 < 3000 ms cooldown for acceleration.
        expect(
          mixed.events.where((e) => e.kind == MotionEventKind.acceleration),
          hasLength(1),
        );

        // 3500 ms after the batch1 acceleration event a new one is allowed.
        final later = _batch([
          const MotionFrame(
            tsUtcMs: 4500,
            monoUs: 0,
            linearAccel: [0.3 * _g, 0, 0],
          ),
        ], startUtcMs: 4500);
        final allowed = MotionAnalyzer.estimate([batch1, later]);
        expect(
          allowed.events
              .where((e) => e.kind == MotionEventKind.acceleration)
              .map((e) => e.tsUtcMs),
          [1000, 4500],
        );
      },
    );

    test('batches without linear data are skipped', () {
      final noLinear = _batch([
        const MotionFrame(tsUtcMs: 1000, monoUs: 0, rawAccel: [0, 9.8, 0]),
      ], hasLinear: false);
      final estimate = MotionAnalyzer.estimate([noLinear]);
      expect(estimate.calibrated, isTrue);
      expect(estimate.events, isEmpty);
    });
  });
}
