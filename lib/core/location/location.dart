import 'dart:async';
import 'dart:math' as math;

import 'package:geolocator/geolocator.dart';

import '../clock.dart';

class LocationFix {
  const LocationFix({
    required this.lat,
    required this.lon,
    required this.accuracyM,
    required this.tsUtcMs,
    this.monoUs = 0,
    this.altitudeM,
    this.altitudeAccuracyM,
    this.speedMps,
    this.speedAccuracyMps,
    this.speedFromGps = false,
    this.headingDeg,
    this.headingAccuracyDeg,
    this.source = 'gps',
    this.demo = false,
  });

  final double lat;
  final double lon;
  final double accuracyM;
  final int tsUtcMs;
  final int monoUs;
  final double? altitudeM;
  final double? altitudeAccuracyM;
  final double? speedMps;
  final double? speedAccuracyMps;
  final bool speedFromGps;
  final double? headingDeg;
  final double? headingAccuracyDeg;
  final String source;
  final bool demo;

  LocationFix copyWith({
    int? tsUtcMs,
    int? monoUs,
    double? speedMps,
    bool? speedFromGps,
    String? source,
    bool? demo,
  }) => LocationFix(
    lat: lat,
    lon: lon,
    accuracyM: accuracyM,
    tsUtcMs: tsUtcMs ?? this.tsUtcMs,
    monoUs: monoUs ?? this.monoUs,
    altitudeM: altitudeM,
    altitudeAccuracyM: altitudeAccuracyM,
    speedMps: speedMps ?? this.speedMps,
    speedAccuracyMps: speedAccuracyMps,
    speedFromGps: speedFromGps ?? this.speedFromGps,
    headingDeg: headingDeg,
    headingAccuracyDeg: headingAccuracyDeg,
    source: source ?? this.source,
    demo: demo ?? this.demo,
  );
}

class LocationException implements Exception {
  const LocationException(this.code, this.message);
  final String code;
  final String message;

  @override
  String toString() => 'LocationException($code): $message';
}

abstract class LocationSource {
  /// Returns true when at least approximate location permission is granted.
  Future<bool> ensurePermission();

  /// Creates a fresh single fix. Throws [LocationException] on failure.
  Future<LocationFix> current({bool demo = false});

  /// Position stream for an active recording. Broadcast per-call stream.
  Stream<LocationFix> watch({bool demo = false});

  Future<void> openAppSettings();
}

class DeviceLocationSource implements LocationSource {
  DeviceLocationSource({AppClock? clock, LocationSource? demoSource})
    : _clock = clock ?? AppClock() {
    _demo = demoSource ?? DemoLocationSource(clock: _clock);
  }

  final AppClock _clock;
  late final LocationSource _demo;

  @override
  Future<bool> ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  @override
  Future<LocationFix> current({bool demo = false}) async {
    if (demo) return _demo.current(demo: true);
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException(
        'service_disabled',
        'Служба геолокации выключена',
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        'permission_denied_forever',
        'Доступ к геолокации запрещён навсегда',
      );
    }
    if (permission == LocationPermission.denied) {
      throw const LocationException(
        'permission_denied',
        'Нет разрешения на геолокацию',
      );
    }
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return _fromPosition(p, demo: false, monoUs: _clock.nowMonoUs());
    } on LocationServiceDisabledException {
      throw const LocationException(
        'service_disabled',
        'Служба геолокации выключена',
      );
    } on TimeoutException {
      throw const LocationException(
        'timeout',
        'Не удалось получить координаты за 15 секунд',
      );
    } catch (e) {
      throw LocationException('unavailable', 'Ошибка геолокации: $e');
    }
  }

  @override
  Stream<LocationFix> watch({bool demo = false}) {
    if (demo) return _demo.watch(demo: true);
    return Geolocator.getPositionStream(
      locationSettings: AndroidSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 0,
        intervalDuration: Duration(seconds: 1),
      ),
    ).map((p) => _fromPosition(p, demo: false, monoUs: _clock.nowMonoUs()));
  }

  LocationFix _fromPosition(
    Position p, {
    required bool demo,
    required int monoUs,
  }) {
    final hasGpsSpeed =
        p.speed >= 0 && p.speed < 100 && (p.speedAccuracy >= 0 || p.speed >= 0);
    return LocationFix(
      lat: p.latitude,
      lon: p.longitude,
      accuracyM: p.accuracy,
      tsUtcMs: p.timestamp.millisecondsSinceEpoch,
      monoUs: monoUs,
      altitudeM: p.altitude,
      altitudeAccuracyM: p.altitudeAccuracy >= 0 ? p.altitudeAccuracy : null,
      speedMps: hasGpsSpeed ? p.speed : null,
      speedAccuracyMps: p.speedAccuracy >= 0 ? p.speedAccuracy : null,
      speedFromGps: hasGpsSpeed,
      headingDeg: p.heading >= 0 && p.heading <= 360 ? p.heading : null,
      headingAccuracyDeg: p.headingAccuracy >= 0 ? p.headingAccuracy : null,
      source: 'gps',
      demo: demo,
    );
  }

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();
}

/// Explicit synthetic route used only when demo mode is on. Never selected as
/// a failure fallback for real GPS.
class DemoLocationSource implements LocationSource {
  DemoLocationSource({AppClock? clock}) : _clock = clock ?? AppClock();

  final AppClock _clock;
  static const _centerLat = 55.751244;
  static const _centerLon = 37.618423;
  final Stopwatch _sinceStart = Stopwatch()..start();
  double _distanceM = 0;
  double _lastSpeedMps = 0;

  double _speedAt(double t) {
    // 0-6s idle, 6-24s acceleration/cruise, 24-36s stop, then drive again,
    // 54-64s stop. Repeats for long recordings.
    final local = t % 80;
    if (local < 6) return 0;
    if (local < 16) return 13.0 * ((local - 6) / 10);
    if (local < 36) return 13.0;
    if (local < 44) return 0;
    if (local < 50) return 9.0 * ((local - 44) / 6);
    if (local < 62) return 9.0;
    if (local < 72) return 0;
    return 11.0 * ((local - 72) / 8).clamp(0.0, 1.0);
  }

  LocationFix _fixAt(double t, {int? tsUtcMs, int? monoUs}) {
    final radiusM = 230.0;
    final speed = _speedAt(t);
    final dt = 0.05;
    // Integrate only the newest tiny step; deterministic from t.
    final prevT = math.max(0.0, t - dt);
    final prevSpeed = _speedAt(prevT);
    // The demo has short stops, so wrapping distance at whole cycles is not
    // necessary for MVP recordings; keep a soft cap by wrapping path laps.
    final angle = (_distanceM + (prevSpeed + speed) * 0.5 * dt) / radiusM;
    final dLat = (radiusM * math.cos(angle)) / 111320.0;
    final dLon =
        (radiusM * math.sin(angle)) /
        (111320.0 * math.cos(_centerLat * math.pi / 180));
    final lat = _centerLat + dLat;
    final lon = _centerLon + dLon;
    final heading =
        ((math.atan2(math.cos(angle), -math.sin(angle)) * 180 / math.pi) +
            360) %
        360;
    return LocationFix(
      lat: lat,
      lon: lon,
      accuracyM: 4.5,
      tsUtcMs: tsUtcMs ?? _clock.nowUtcMs(),
      monoUs: monoUs ?? _clock.nowMonoUs(),
      altitudeM: 150,
      altitudeAccuracyM: 5,
      speedMps: speed,
      speedAccuracyMps: 0.4,
      speedFromGps: true,
      headingDeg: speed > 0.2 ? heading : null,
      source: 'demo_gps',
      demo: true,
    );
  }

  @override
  Future<bool> ensurePermission() async => true;

  @override
  Future<LocationFix> current({bool demo = true}) async {
    // Advance the loop by one small step per single fix.
    final t = _sinceStart.elapsedMilliseconds / 1000.0;
    _lastSpeedMps = _speedAt(t);
    _distanceM += _lastSpeedMps * 0.05;
    return _fixAt(t);
  }

  @override
  Stream<LocationFix> watch({bool demo = true}) {
    return Stream<LocationFix>.periodic(const Duration(seconds: 1), (_) {
      final t = _sinceStart.elapsedMilliseconds / 1000.0;
      final speed = _speedAt(t);
      _distanceM += (speed + _lastSpeedMps) * 0.5 * 1.0;
      _lastSpeedMps = speed;
      return _fixAt(t);
    });
  }

  @override
  Future<void> openAppSettings() async {}
}

enum GpsRejectReason { invalidCoords, stale, lowAccuracy, nonMonotonic, jump }

class GpsFilterResult {
  const GpsFilterResult.accepted({
    required this.distanceDeltaM,
    required this.segment,
  }) : accepted = true,
       rejectReason = null;

  const GpsFilterResult.rejected(this.rejectReason)
    : accepted = false,
      distanceDeltaM = 0,
      segment = 0;

  final bool accepted;
  final GpsRejectReason? rejectReason;
  final double distanceDeltaM;
  final int segment;
}

/// Stateful GPS quality gate. It can start a new segment after signal loss or
/// an implausible jump, but never interpolates missing points.
class GpsTrackFilter {
  GpsTrackFilter({
    this.maxAccuracyM = 50,
    this.maxAgeMs = 5000,
    this.maxFutureSkewMs = 5000,
    this.maxSpeedMps = 55,
    this.gapMs = 6000,
    this.stationarySpeedMps = 1.5,
    this.stationaryNoiseM = 10,
  });

  final double maxAccuracyM;
  final int maxAgeMs;
  final int maxFutureSkewMs;
  final double maxSpeedMps;
  final int gapMs;
  final double stationarySpeedMps;
  final double stationaryNoiseM;

  LocationFix? _lastAccepted;
  int _segment = 0;
  int _rejectedCount = 0;
  bool _needsNewSegment = false;

  LocationFix? get lastAccepted => _lastAccepted;
  int get segment => _segment;
  int get rejectedCount => _rejectedCount;
  int get acceptedCount => _acceptedCount;
  int _acceptedCount = 0;

  void reset() {
    _lastAccepted = null;
    _segment = 0;
    _rejectedCount = 0;
    _acceptedCount = 0;
    _needsNewSegment = false;
  }

  GpsFilterResult add(LocationFix fix, {required int nowUtcMs}) {
    final valid =
        fix.lat.isFinite &&
        fix.lon.isFinite &&
        fix.lat >= -90 &&
        fix.lat <= 90 &&
        fix.lon >= -180 &&
        fix.lon <= 180 &&
        fix.lat != 0 &&
        fix.lon != 0;
    if (!valid) return _reject(GpsRejectReason.invalidCoords);
    if (!fix.accuracyM.isFinite ||
        fix.accuracyM <= 0 ||
        fix.accuracyM > maxAccuracyM) {
      return _reject(GpsRejectReason.lowAccuracy);
    }
    final age = nowUtcMs - fix.tsUtcMs;
    if (age > maxAgeMs || age < -maxFutureSkewMs) {
      return _reject(GpsRejectReason.stale);
    }

    final prev = _lastAccepted;
    if (prev == null) {
      _lastAccepted = fix;
      _segment = 0;
      _acceptedCount = 1;
      _needsNewSegment = false;
      return GpsFilterResult.accepted(distanceDeltaM: 0, segment: _segment);
    }

    final dtMs = fix.tsUtcMs - prev.tsUtcMs;
    if (dtMs <= 0) return _reject(GpsRejectReason.nonMonotonic);
    final dtSec = dtMs / 1000.0;
    final dist = haversineMeters(prev.lat, prev.lon, fix.lat, fix.lon);
    final impliedSpeed = dist / dtSec;
    final gap = dtMs > gapMs || _needsNewSegment;
    final allowed = maxSpeedMps * dtSec + (prev.accuracyM + fix.accuracyM) + 15;
    if (impliedSpeed > maxSpeedMps && dist > allowed) {
      // Remember that the next valid point should not be connected across this.
      _needsNewSegment = true;
      return _reject(GpsRejectReason.jump);
    }
    if (gap) {
      _segment++;
      _lastAccepted = fix;
      _acceptedCount++;
      _needsNewSegment = false;
      return GpsFilterResult.accepted(distanceDeltaM: 0, segment: _segment);
    }

    var delta = dist;
    // Stationary GNSS noise is kept as a point (so the trace and timestamps
    // stay truthful) but does not accumulate phantom mileage.
    final speed = fix.speedMps;
    final prevSpeed = prev.speedMps;
    final stationary =
        speed != null &&
        prevSpeed != null &&
        speed < stationarySpeedMps &&
        prevSpeed < stationarySpeedMps &&
        dist < stationaryNoiseM;
    if (stationary) delta = 0;

    _lastAccepted = fix;
    _acceptedCount++;
    return GpsFilterResult.accepted(distanceDeltaM: delta, segment: _segment);
  }

  GpsFilterResult _reject(GpsRejectReason reason) {
    _rejectedCount++;
    return GpsFilterResult.rejected(reason);
  }
}

const earthRadiusM = 6371008.8;

double haversineMeters(double lat1, double lon1, double lat2, double lon2) {
  final dLat = (lat2 - lat1) * math.pi / 180;
  final dLon = (lon2 - lon1) * math.pi / 180;
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(lat1 * math.pi / 180) *
          math.cos(lat2 * math.pi / 180) *
          math.sin(dLon / 2) *
          math.sin(dLon / 2);
  return 2 * earthRadiusM * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

int gpsSpeedToKmh(double mps) => (mps * 3.6).round();
