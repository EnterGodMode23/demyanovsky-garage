import 'dart:math' as math;
import 'dart:typed_data';

const double standardGravity = 9.80665;

enum ForwardDirection { top, bottom, left, right }

class MotionFrame {
  const MotionFrame({
    required this.tsUtcMs,
    required this.monoUs,
    this.rawAccel,
    this.linearAccel,
    this.gyro,
  });

  final int tsUtcMs;
  final int monoUs;

  /// Accelerometer including gravity, m/s², device axes.
  final List<double>? rawAccel;

  /// Linear acceleration without gravity, m/s², device axes unless transformed
  /// by a calibration before packing.
  final List<double>? linearAccel;

  /// Angular velocity, rad/s, device axes.
  final List<double>? gyro;
}

class MotionCalibration {
  const MotionCalibration({
    required this.direction,
    required this.up,
    required this.forward,
    required this.right,
    required this.quality,
    required this.calibratedAtUtcMs,
  });

  final ForwardDirection direction;
  final List<double> up;
  final List<double> forward;
  final List<double> right;
  final double quality;
  final int calibratedAtUtcMs;

  Map<String, dynamic> toJson() => {
    'direction': direction.name,
    'up': up,
    'forward': forward,
    'right': right,
    'quality': quality,
    'calibratedAtUtcMs': calibratedAtUtcMs,
  };

  static MotionCalibration? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    try {
      final dir = ForwardDirection.values.byName(json['direction'] as String);
      List<double> vec(dynamic v) =>
          (v as List).map((e) => (e as num).toDouble()).toList();
      return MotionCalibration(
        direction: dir,
        up: vec(json['up']),
        forward: vec(json['forward']),
        right: vec(json['right']),
        quality: (json['quality'] as num).toDouble(),
        calibratedAtUtcMs: (json['calibratedAtUtcMs'] as num).toInt(),
      );
    } catch (_) {
      return null;
    }
  }
}

List<double> _normalize(List<double> v) {
  final len = math.sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2]);
  if (len < 1e-9) return [0, 0, 0];
  return [v[0] / len, v[1] / len, v[2] / len];
}

double _dot(List<double> a, List<double> b) =>
    a[0] * b[0] + a[1] * b[1] + a[2] * b[2];

List<double> _cross(List<double> a, List<double> b) => [
  a[1] * b[2] - a[2] * b[1],
  a[2] * b[0] - a[0] * b[2],
  a[0] * b[1] - a[1] * b[0],
];

List<double> _directionVector(ForwardDirection d) => switch (d) {
  ForwardDirection.top => [0, 1, 0],
  ForwardDirection.bottom => [0, -1, 0],
  ForwardDirection.left => [-1, 0, 0],
  ForwardDirection.right => [1, 0, 0],
};

/// Collects accelerometer samples while the car stands still, then derives an
/// orthonormal car basis from gravity + the user's selected phone direction.
/// The yaw of the phone inside the car is therefore an explicit user choice.
class MotionCalibrationCollector {
  MotionCalibrationCollector({this.minSamples = 15, this.maxStd = 0.65});

  final int minSamples;
  final double maxStd;
  final List<List<double>> _samples = [];

  int get sampleCount => _samples.length;

  List<double>? get _mean {
    if (_samples.isEmpty) return null;
    final sum = [0.0, 0.0, 0.0];
    for (final s in _samples) {
      sum[0] += s[0];
      sum[1] += s[1];
      sum[2] += s[2];
    }
    return [
      sum[0] / _samples.length,
      sum[1] / _samples.length,
      sum[2] / _samples.length,
    ];
  }

  double get _std {
    final mean = _mean;
    if (mean == null || _samples.length < 2) return double.infinity;
    var variance = 0.0;
    for (final s in _samples) {
      variance +=
          math.pow(s[0] - mean[0], 2) +
          math.pow(s[1] - mean[1], 2) +
          math.pow(s[2] - mean[2], 2);
    }
    return math.sqrt(variance / (_samples.length * 3));
  }

  double get meanMagnitude {
    final m = _mean;
    if (m == null) return 0;
    return math.sqrt(m[0] * m[0] + m[1] * m[1] + m[2] * m[2]);
  }

  bool get isStationary {
    final mag = meanMagnitude;
    return _samples.length >= minSamples &&
        _std <= maxStd &&
        mag >= 8.4 &&
        mag <= 11.4;
  }

  bool get isReady => isStationary;

  /// 0..1 indicator, only meaningful once samples exist.
  double get stabilityScore {
    if (_samples.isEmpty) return 0;
    final mag = meanMagnitude;
    final gravityScore = (1 - (mag - 9.81).abs() / 2.0).clamp(0.0, 1.0);
    final stillScore = (1 - _std / (maxStd * 2)).clamp(0.0, 1.0);
    return (gravityScore.toDouble() * stillScore.toDouble()).clamp(0.0, 1.0);
  }

  void add(List<double> accel) {
    if (accel.length < 3 || accel.any((v) => !v.isFinite)) return;
    _samples.add([accel[0], accel[1], accel[2]]);
    if (_samples.length > 300) _samples.removeAt(0);
  }

  void clear() => _samples.clear();

  MotionCalibration? build(
    ForwardDirection direction, {
    required int nowUtcMs,
  }) {
    if (!isStationary) return null;
    final mean = _mean!;
    final up = _normalize(mean);
    final rawForward = _directionVector(direction);
    final projection = _dot(rawForward, up);
    final projected = [
      rawForward[0] - projection * up[0],
      rawForward[1] - projection * up[1],
      rawForward[2] - projection * up[2],
    ];
    final forwardLength = math.sqrt(_dot(projected, projected));
    // If the phone's chosen axis points at the sky, yaw is undefined.
    if (forwardLength < 0.35) return null;
    final forward = _normalize(projected);
    final right = _normalize(_cross(forward, up));
    final score = stabilityScore;
    return MotionCalibration(
      direction: direction,
      up: up,
      forward: forward,
      right: right,
      quality: (score * forwardLength).clamp(0.0, 1.0).toDouble(),
      calibratedAtUtcMs: nowUtcMs,
    );
  }
}

class ProcessedMotion {
  const ProcessedMotion({
    this.longitudinalG,
    this.lateralG,
    this.verticalG,
    required this.magnitudeG,
    required this.calibrated,
  });

  final double? longitudinalG;
  final double? lateralG;
  final double? verticalG;
  final double magnitudeG;
  final bool calibrated;

  /// Linear acceleration projected into car axes, m/s², order L, R, U.
  List<double>? get carLinearMps2 {
    if (longitudinalG == null || lateralG == null || verticalG == null) {
      return null;
    }
    return [
      longitudinalG! * standardGravity,
      lateralG! * standardGravity,
      verticalG! * standardGravity,
    ];
  }
}

class MotionProcessor {
  MotionProcessor({this.calibration});

  MotionCalibration? calibration;

  ProcessedMotion process(MotionFrame frame) {
    final linear = frame.linearAccel;
    if (linear == null || linear.length < 3) {
      return const ProcessedMotion(magnitudeG: 0, calibrated: false);
    }
    final magnitude = math.sqrt(
      linear[0] * linear[0] + linear[1] * linear[1] + linear[2] * linear[2],
    );
    final c = calibration;
    if (c == null) {
      return ProcessedMotion(
        magnitudeG: magnitude / standardGravity,
        calibrated: false,
      );
    }
    return ProcessedMotion(
      longitudinalG: _dot(linear, c.forward) / standardGravity,
      lateralG: _dot(linear, c.right) / standardGravity,
      verticalG: _dot(linear, c.up) / standardGravity,
      magnitudeG: magnitude / standardGravity,
      calibrated: true,
    );
  }

  /// Applies calibration to a frame before persistence. Raw accelerometer
  /// stays in device axes; linear slots become car L/R/U when calibrated.
  MotionFrame applyCalibration(MotionFrame frame) {
    final c = calibration;
    final linear = frame.linearAccel;
    if (c == null || linear == null || linear.length < 3) return frame;
    final l = _dot(linear, c.forward);
    final r = _dot(linear, c.right);
    final u = _dot(linear, c.up);
    return MotionFrame(
      tsUtcMs: frame.tsUtcMs,
      monoUs: frame.monoUs,
      rawAccel: frame.rawAccel,
      linearAccel: [l, r, u],
      gyro: frame.gyro,
    );
  }
}

const motionFloatsPerFrame = 9;
const motionBytesPerFrame = motionFloatsPerFrame * 4;

class MotionPacker {
  /// Layout per frame (little-endian float32): raw xyz, linear xyz, gyro xyz.
  /// Missing vectors are zero-filled; batch flags record which are real.
  static Uint8List pack(List<MotionFrame> frames) {
    final data = ByteData(frames.length * motionBytesPerFrame);
    for (var i = 0; i < frames.length; i++) {
      final f = frames[i];
      final base = i * motionFloatsPerFrame;
      void put(int offset, List<double>? v) {
        if (v == null || v.length < 3) return;
        data.setFloat32((base + offset) * 4, v[0], Endian.little);
        data.setFloat32((base + offset + 1) * 4, v[1], Endian.little);
        data.setFloat32((base + offset + 2) * 4, v[2], Endian.little);
      }

      put(0, f.rawAccel);
      put(3, f.linearAccel);
      put(6, f.gyro);
    }
    return data.buffer.asUint8List();
  }

  static List<MotionFrame> unpack(
    Uint8List bytes, {
    required int startUtcMs,
    required int startMonoUs,
    int durationMs = 0,
  }) {
    final count = bytes.length ~/ motionBytesPerFrame;
    if (count == 0) return const [];
    final data = ByteData.sublistView(bytes);
    final frames = <MotionFrame>[];
    for (var i = 0; i < count; i++) {
      final base = i * motionFloatsPerFrame;
      List<double>? get(int offset) {
        if ((base + offset + 2) * 4 + 4 > bytes.length) return null;
        return [
          data.getFloat32((base + offset) * 4, Endian.little),
          data.getFloat32((base + offset + 1) * 4, Endian.little),
          data.getFloat32((base + offset + 2) * 4, Endian.little),
        ];
      }

      final offsetUs = count <= 1 ? 0 : (durationMs * 1000 * i) ~/ (count - 1);
      frames.add(
        MotionFrame(
          tsUtcMs: startUtcMs + (durationMs * i) ~/ math.max(1, count),
          monoUs: startMonoUs + offsetUs,
          rawAccel: get(0),
          linearAccel: get(3),
          gyro: get(6),
        ),
      );
    }
    return frames;
  }
}

class MotionBatchData {
  const MotionBatchData({
    required this.startUtcMs,
    required this.startMonoUs,
    required this.durationMs,
    required this.frameCount,
    required this.packed,
    required this.calibrated,
    required this.hasAccel,
    required this.hasLinear,
    required this.hasGyro,
    required this.demo,
  });

  final int startUtcMs;
  final int startMonoUs;
  final int durationMs;
  final int frameCount;
  final Uint8List packed;
  final bool calibrated;
  final bool hasAccel;
  final bool hasLinear;
  final bool hasGyro;
  final bool demo;
}

class MotionPeaks {
  const MotionPeaks({
    this.maxLongitudinalG,
    this.minLongitudinalG,
    this.maxLateralAbsG,
    this.maxMagnitudeG,
  });

  final double? maxLongitudinalG;
  final double? minLongitudinalG;
  final double? maxLateralAbsG;
  final double? maxMagnitudeG;
}

MotionPeaks summarizeMotionFrames(
  List<MotionFrame> frames, {
  required bool calibrated,
}) {
  double? maxLong;
  double? minLong;
  double? maxLatAbs;
  double? maxMag;
  for (final f in frames) {
    final linear = f.linearAccel;
    if (linear == null || linear.length < 3) continue;
    final magnitude =
        math.sqrt(
          linear[0] * linear[0] + linear[1] * linear[1] + linear[2] * linear[2],
        ) /
        standardGravity;
    if (magnitude.isFinite) {
      maxMag = maxMag == null ? magnitude : math.max(maxMag, magnitude);
    }
    if (calibrated) {
      // Stored calibrated linear slots are already L/R/U.
      final long = linear[0] / standardGravity;
      final lat = linear[1] / standardGravity;
      if (long.isFinite) {
        maxLong = maxLong == null ? long : math.max(maxLong, long);
        minLong = minLong == null ? long : math.min(minLong, long);
      }
      if (lat.isFinite) {
        final abs = lat.abs();
        maxLatAbs = maxLatAbs == null ? abs : math.max(maxLatAbs, abs);
      }
    }
  }
  return MotionPeaks(
    maxLongitudinalG: maxLong,
    minLongitudinalG: minLong,
    maxLateralAbsG: maxLatAbs,
    maxMagnitudeG: maxMag,
  );
}

enum MotionEventKind { acceleration, braking, cornering }

class EstimatedMotionEvent {
  const EstimatedMotionEvent({
    required this.tsUtcMs,
    required this.kind,
    required this.valueG,
    required this.durationMs,
  });

  final int tsUtcMs;
  final MotionEventKind kind;
  final double valueG;
  final int durationMs;
}

class MotionAnalyzer {
  static const double longitudinalThresholdG = 0.22;
  static const double lateralThresholdG = 0.30;
  static const int cooldownMs = 3000;

  static MobileEstimate estimate(List<MotionBatchData> batches) {
    final events = <EstimatedMotionEvent>[];
    final lastEventMs = <MotionEventKind, int>{};
    final framesWithMag = <List<double>>[];
    for (final batch in batches) {
      if (!batch.hasLinear) continue;
      final frames = MotionPacker.unpack(
        batch.packed,
        startUtcMs: batch.startUtcMs,
        startMonoUs: batch.startMonoUs,
        durationMs: batch.durationMs,
      );
      for (var i = 0; i < frames.length; i++) {
        final l = frames[i].linearAccel;
        if (l == null || l.length < 3) continue;
        final ts = frames[i].tsUtcMs;
        final long = l[0] / standardGravity;
        final lat = l[1] / standardGravity;
        final mag =
            math.sqrt(l[0] * l[0] + l[1] * l[1] + l[2] * l[2]) /
            standardGravity;
        framesWithMag.add([ts.toDouble(), long, lat, mag]);
        if (!batch.calibrated) continue;
        void maybe(MotionEventKind kind, double value, double threshold) {
          if (value.abs() < threshold) return;
          final last = lastEventMs[kind];
          if (last != null && ts - last < cooldownMs) return;
          lastEventMs[kind] = ts;
          events.add(
            EstimatedMotionEvent(
              tsUtcMs: ts,
              kind: kind,
              valueG: value,
              durationMs: batch.frameCount <= 1
                  ? batch.durationMs
                  : (batch.durationMs / batch.frameCount).round(),
            ),
          );
        }

        if (long >= longitudinalThresholdG) {
          maybe(MotionEventKind.acceleration, long, longitudinalThresholdG);
        }
        if (long <= -longitudinalThresholdG) {
          maybe(MotionEventKind.braking, long, longitudinalThresholdG);
        }
        if (lat.abs() >= lateralThresholdG) {
          maybe(MotionEventKind.cornering, lat, lateralThresholdG);
        }
      }
    }
    events.sort((a, b) => a.tsUtcMs.compareTo(b.tsUtcMs));
    return MobileEstimate(
      events: events,
      calibrated: batches.any((b) => b.calibrated),
    );
  }
}

class MobileEstimate {
  const MobileEstimate({required this.events, required this.calibrated});
  final List<EstimatedMotionEvent> events;
  final bool calibrated;
}

abstract class MotionSource {
  Stream<MotionFrame> get frames;
  Stream<List<double>> get rawAccel;
  bool get isRunning;
  Future<void> start({bool demo = false});
  Future<void> stop();
}
