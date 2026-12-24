import 'package:demyanovsky_garage/core/location/location.dart';
import 'package:flutter_test/flutter_test.dart';

LocationFix _fix({
  double lat = 55.75,
  double lon = 37.62,
  double accuracy = 5,
  required int ts,
  int monoUs = 0,
  double? speed = 10,
  bool speedFromGps = true,
  String source = 'gps',
}) => LocationFix(
  lat: lat,
  lon: lon,
  accuracyM: accuracy,
  tsUtcMs: ts,
  monoUs: monoUs,
  speedMps: speed,
  speedFromGps: speedFromGps,
  source: source,
);

void main() {
  group('haversineMeters', () {
    test('one degree of latitude is about 111.2 km', () {
      expect(haversineMeters(55.75, 37.62, 56.75, 37.62), closeTo(111195, 60));
    });

    test('identical points are zero metres apart', () {
      expect(haversineMeters(55.75, 37.62, 55.75, 37.62), 0);
    });

    test('gpsSpeedToKmh converts m/s to rounded km/h', () {
      expect(gpsSpeedToKmh(10), 36);
      expect(gpsSpeedToKmh(0), 0);
    });
  });

  group('GpsTrackFilter', () {
    test('accepts first valid fix as segment 0', () {
      final f = GpsTrackFilter();
      final r = f.add(_fix(ts: 1000), nowUtcMs: 1000);
      expect(r.accepted, isTrue);
      expect(r.segment, 0);
      expect(r.distanceDeltaM, 0);
      expect(f.acceptedCount, 1);
      expect(f.rejectedCount, 0);
      expect(f.lastAccepted, isNotNull);
    });

    test('rejects invalid coordinates and zero/NaN input', () {
      final f = GpsTrackFilter();
      expect(
        f.add(_fix(lat: 0, lon: 0, ts: 1000), nowUtcMs: 1000).rejectReason,
        GpsRejectReason.invalidCoords,
      );
      expect(
        f.add(_fix(lat: 91, ts: 1000), nowUtcMs: 1000).rejectReason,
        GpsRejectReason.invalidCoords,
      );
      expect(
        f
            .add(_fix(lat: 55.75, lon: 181, ts: 1000), nowUtcMs: 1000)
            .rejectReason,
        GpsRejectReason.invalidCoords,
      );
      expect(
        f.add(_fix(lat: double.nan, ts: 1000), nowUtcMs: 1000).rejectReason,
        GpsRejectReason.invalidCoords,
      );
      expect(f.acceptedCount, 0);
      expect(f.rejectedCount, 4);
    });

    test(
      'rejects low accuracy, non-positive accuracy and non-finite accuracy',
      () {
        final f = GpsTrackFilter(maxAccuracyM: 50);
        expect(
          f.add(_fix(accuracy: 50.1, ts: 1000), nowUtcMs: 1000).rejectReason,
          GpsRejectReason.lowAccuracy,
        );
        expect(
          f.add(_fix(accuracy: 0, ts: 1000), nowUtcMs: 1000).rejectReason,
          GpsRejectReason.lowAccuracy,
        );
        expect(
          f
              .add(_fix(accuracy: double.infinity, ts: 1000), nowUtcMs: 1000)
              .rejectReason,
          GpsRejectReason.lowAccuracy,
        );
        expect(
          f.add(_fix(accuracy: 50, ts: 1000), nowUtcMs: 1000).accepted,
          isTrue,
        );
      },
    );

    test('rejects stale fixes and far-future timestamps', () {
      final f = GpsTrackFilter(maxAgeMs: 5000, maxFutureSkewMs: 5000);
      expect(
        f.add(_fix(ts: 1000), nowUtcMs: 6001).rejectReason,
        GpsRejectReason.stale,
      );
      expect(
        f.add(_fix(ts: 12000), nowUtcMs: 1000).rejectReason,
        GpsRejectReason.stale,
      );
      expect(f.add(_fix(ts: 1000), nowUtcMs: 6000).accepted, isTrue);
    });

    test(
      'accumulates short normal track distance and rejects non-monotonic time',
      () {
        final f = GpsTrackFilter();
        // ~11.1 m north per 0.0001 degree; 1 s apart, 10 m/s speed.
        var lat = 55.7500;
        var ts = 1000;
        expect(
          f
              .add(
                _fix(lat: lat, ts: ts),
                nowUtcMs: ts,
              )
              .accepted,
          isTrue,
        );
        for (var i = 0; i < 4; i++) {
          lat += 0.0001;
          ts += 1000;
          final r = f.add(
            _fix(lat: lat, ts: ts),
            nowUtcMs: ts,
          );
          expect(r.accepted, isTrue);
          expect(r.distanceDeltaM, closeTo(11.1, 0.5));
          expect(r.segment, 0);
        }
        expect(f.acceptedCount, 5);
        expect(
          f
              .add(
                _fix(lat: lat, ts: ts),
                nowUtcMs: ts,
              )
              .rejectReason,
          GpsRejectReason.nonMonotonic,
        );
        expect(
          f
              .add(
                _fix(lat: lat + 0.0001, ts: ts - 1),
                nowUtcMs: ts,
              )
              .rejectReason,
          GpsRejectReason.nonMonotonic,
        );
        expect(f.rejectedCount, 2);
      },
    );

    test('rejects an implausible jump and starts a new segment without bridging it', () {
      final f = GpsTrackFilter();
      f.add(_fix(lat: 55.7500, ts: 1000), nowUtcMs: 1000);
      // ~1.1 km in one second.
      final jump = f.add(_fix(lat: 55.7600, ts: 2000), nowUtcMs: 2000);
      expect(jump.accepted, isFalse);
      expect(jump.rejectReason, GpsRejectReason.jump);
      expect(f.rejectedCount, 1);
      expect(f.lastAccepted!.lat, 55.7500);

      // First plausible fix after the jump starts segment 1 with zero delta.
      final after = f.add(_fix(lat: 55.7501, ts: 3000), nowUtcMs: 3000);
      expect(after.accepted, isTrue);
      expect(after.segment, 1);
      expect(after.distanceDeltaM, 0);
      expect(f.lastAccepted!.lat, 55.7501);

      // Normal accumulation continues in segment 1.
      final next = f.add(_fix(lat: 55.7502, ts: 4000), nowUtcMs: 4000);
      expect(next.accepted, isTrue);
      expect(next.segment, 1);
      expect(next.distanceDeltaM, closeTo(11.1, 0.5));
    });

    test('a time gap starts a new segment and does not add distance', () {
      final f = GpsTrackFilter(gapMs: 6000);
      f.add(_fix(lat: 55.7500, ts: 1000), nowUtcMs: 1000);
      // 7 s gap, ~11 m: plausible speed but above gap threshold.
      final r = f.add(_fix(lat: 55.7501, ts: 8000), nowUtcMs: 8000);
      expect(r.accepted, isTrue);
      expect(r.segment, 1);
      expect(r.distanceDeltaM, 0);

      final next = f.add(_fix(lat: 55.7502, ts: 9000), nowUtcMs: 9000);
      expect(next.segment, 1);
      expect(next.distanceDeltaM, closeTo(11.1, 0.5));
    });

    test(
      'stationary GNSS jitter keeps points but adds no phantom distance',
      () {
        final f = GpsTrackFilter();
        f.add(_fix(lat: 55.7500, ts: 1000, speed: 0), nowUtcMs: 1000);
        // ~5.5 m of noise, both fixes report stationary speed.
        final r = f.add(
          _fix(lat: 55.75005, ts: 2000, speed: 0.1),
          nowUtcMs: 2000,
        );
        expect(r.accepted, isTrue);
        expect(r.distanceDeltaM, 0);
        expect(r.segment, 0);

        // Same noise distance, but now moving fast: distance is counted.
        final moving = f.add(
          _fix(lat: 55.75010, ts: 3000, speed: 2.5),
          nowUtcMs: 3000,
        );
        expect(moving.accepted, isTrue);
        expect(moving.distanceDeltaM, closeTo(5.56, 0.3));
      },
    );

    test(
      'stationary detection requires speed on both current and previous fix',
      () {
        final f = GpsTrackFilter();
        f.add(_fix(lat: 55.7500, ts: 1000, speed: null), nowUtcMs: 1000);
        final r = f.add(
          _fix(lat: 55.75005, ts: 2000, speed: 0),
          nowUtcMs: 2000,
        );
        expect(r.accepted, isTrue);
        expect(r.distanceDeltaM, greaterThan(0));
      },
    );

    test('reset clears history, counters and segment', () {
      final f = GpsTrackFilter();
      f.add(_fix(ts: 1000), nowUtcMs: 1000);
      f.add(_fix(lat: 55.76, ts: 2000), nowUtcMs: 2000);
      expect(f.rejectedCount, 1);
      f.reset();
      expect(f.lastAccepted, isNull);
      expect(f.segment, 0);
      expect(f.rejectedCount, 0);
      expect(f.acceptedCount, 0);
      final first = f.add(_fix(lat: 55.76, ts: 3000), nowUtcMs: 3000);
      expect(first.segment, 0);
      expect(first.distanceDeltaM, 0);
      expect(f.acceptedCount, 1);
    });
  });

  group('DemoLocationSource', () {
    test('marks fixes as explicit demo and needs no permission', () async {
      final src = DemoLocationSource();
      expect(await src.ensurePermission(), isTrue);
      final fix = await src.current();
      expect(fix.demo, isTrue);
      expect(fix.source, 'demo_gps');
      expect(fix.lat.isFinite && fix.lon.isFinite, isTrue);
      expect(fix.accuracyM, greaterThan(0));
    });
  });
}
