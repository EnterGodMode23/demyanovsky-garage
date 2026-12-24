import 'dart:io';
import 'dart:typed_data';

import 'package:demyanovsky_garage/core/database/app_database.dart';
import 'package:demyanovsky_garage/core/obd/elm327.dart';
import 'package:demyanovsky_garage/core/recording/export_service.dart';
import 'package:demyanovsky_garage/core/recording/exporters.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

Trip _trip({int id = 7, bool demo = false, int startedAt = 1700000000000}) =>
    Trip(
      id: id,
      vehicleId: 1,
      startedAtUtcMs: startedAt,
      endedAtUtcMs: startedAt + 60000,
      startMonoUs: 100,
      status: 'completed',
      distanceM: 123.4,
      movingMs: 30000,
      stoppedMs: 10000,
      avgSpeedKmh: 14.8,
      movingAvgSpeedKmh: 29.6,
      maxGpsSpeedKmh: 60,
      maxObdSpeedKmh: 59,
      gapCount: 1,
      locationCount: 3,
      motionBatchCount: 1,
      obdSampleCount: 1,
      hasGps: true,
      hasImu: true,
      hasObd: true,
      demo: demo,
      updatedAtUtcMs: startedAt + 60000,
    );

LocationSample _loc({
  int id = 1,
  int ts = 1700000001000,
  double lat = 55.75,
  double lon = 37.62,
  double accuracy = 4.5,
  double? altitude = 150,
  double? speed = 10,
  bool speedFromGps = true,
  double? heading = 90,
  bool accepted = true,
  String? rejectReason,
  double delta = 11.1,
  int segment = 0,
  String source = 'gps',
  bool demo = false,
}) => LocationSample(
  id: id,
  tripId: 7,
  tsUtcMs: ts,
  monoUs: 1000,
  lat: lat,
  lon: lon,
  accuracyM: accuracy,
  altitudeM: altitude,
  altitudeAccuracyM: 3,
  speedMps: speed,
  speedAccuracyMps: 0.4,
  speedFromGps: speedFromGps,
  headingDeg: heading,
  accepted: accepted,
  rejectReason: rejectReason,
  distanceDeltaM: delta,
  segment: segment,
  source: source,
  demo: demo,
);

MotionBatche _motion({
  bool calibrated = true,
  double? quality = 0.87,
  double? maxLong = 0.31,
  double? minLong = -0.42,
  double? maxLat = 0.28,
  double? maxMag = 0.55,
  bool demo = false,
  int startUtcMs = 1700000001000,
}) => MotionBatche(
  id: 1,
  tripId: 7,
  startUtcMs: startUtcMs,
  startMonoUs: 0,
  durationMs: 1000,
  frameCount: 25,
  nominalHz: 25,
  packedData: Uint8List(0),
  hasAccel: true,
  hasLinear: true,
  hasGyro: true,
  hasPressure: false,
  calibrated: calibrated,
  calibrationQuality: quality,
  maxLongitudinalG: maxLong,
  minLongitudinalG: minLong,
  maxLateralAbsG: maxLat,
  maxMagnitudeG: maxMag,
  source: demo ? 'demo_imu' : 'imu',
  demo: demo,
);

ObdSample _obd({
  double value = 750,
  String unit = 'об/мин',
  String pid = '010C',
  String quality = 'valid',
  String source = 'obd',
  bool demo = false,
}) => ObdSample(
  id: 1,
  tripId: 7,
  tsUtcMs: 1700000002000,
  monoUs: 2000,
  pid: pid,
  name: 'Обороты',
  value: value,
  unit: unit,
  quality: quality,
  source: source,
  rawHex: '0BB8',
  demo: demo,
);

void main() {
  group('buildGpx', () {
    test(
      'writes accepted points only, sorted by time and split by segment',
      () {
        final trip = _trip();
        final samples = [
          _loc(id: 3, ts: 1700000003000, lat: 55.7502, segment: 1, delta: 0),
          _loc(id: 1, ts: 1700000001000, lat: 55.7500, segment: 0),
          _loc(
            id: 2,
            ts: 1700000002000,
            accepted: false,
            rejectReason: 'jump',
            lat: 99.0,
          ),
          _loc(
            id: 4,
            ts: 1700000004000,
            lat: 55.7503,
            segment: 1,
            speed: null,
            heading: null,
            altitude: null,
          ),
        ];
        final gpx = buildGpx(trip: trip, samples: samples);
        expect(gpx, startsWith('<?xml version="1.0" encoding="UTF-8"?>'));
        expect(
          gpx,
          contains('<gpx version="1.1" creator="Demyanovsky Garage"'),
        );
        expect(gpx, contains('<name>Поездка #7</name>'));
        expect(gpx, contains('<desc>Запись Demyanovsky Garage</desc>'));
        expect(gpx, contains('lat="55.7500000" lon="37.6200000"'));
        expect(gpx, isNot(contains('99.0000000')));
        expect(gpx, isNot(contains('jump')));
        expect('<trkseg>'.allMatches(gpx).length, 2);
        expect('</trkseg>'.allMatches(gpx).length, 2);
        // Segment boundary falls between ts=1000 and ts=3000.
        final firstSeg = gpx.indexOf('<trkseg>');
        final close = gpx.indexOf('</trkseg>');
        expect(gpx.indexOf('2023-11-14T22:13:21.000Z'), greaterThan(firstSeg));
        expect(gpx.indexOf('2023-11-14T22:13:23.000Z'), greaterThan(close));
        expect(gpx, contains('<ele>150.00</ele>'));
        expect(gpx, contains('<course>90.0</course>'));
        expect(gpx, contains('<speed>10.00</speed>'));
        expect(gpx, contains('<accuracy>4.50</accuracy><segment>1</segment>'));
        final firstPoint = gpx.indexOf('<trkpt');
        final secondPoint = gpx.indexOf('<trkpt', firstPoint + 1);
        expect(
          gpx.substring(firstPoint, secondPoint),
          contains('22:13:21.000Z'),
        );
        // Point without speed/heading/altitude omits those elements.
        final lastPoint = gpx.substring(gpx.lastIndexOf('<trkpt'));
        expect(lastPoint, isNot(contains('<speed>')));
        expect(lastPoint, isNot(contains('<course>')));
        expect(lastPoint, isNot(contains('<ele>')));
      },
    );

    test('demo trip gets a demo description and no points means no trkseg', () {
      final gpx = buildGpx(trip: _trip(demo: true), samples: const []);
      expect(gpx, contains('<desc>Демо-данные</desc>'));
      expect(gpx, isNot(contains('<trkseg>')));
      expect(gpx.trimRight(), endsWith('</gpx>'));
    });
  });

  group('buildTelemetryCsv', () {
    test('writes header and accepted location, motion and OBD rows', () {
      final csv = buildTelemetryCsv(
        trip: _trip(),
        locations: [
          _loc(),
          _loc(
            id: 2,
            ts: 1700000002500,
            lat: 1.0,
            speedFromGps: false,
            speed: 8,
            source: 'gps',
          ),
          _loc(id: 3, ts: 1700000003000, lat: 2.0, accepted: false),
        ],
        motionBatches: [
          _motion(),
          _motion(
            calibrated: false,
            quality: null,
            maxLong: null,
            minLong: null,
            maxLat: null,
            maxMag: 0.2,
            demo: true,
            startUtcMs: 1700000005000,
          ),
        ],
        obdSamples: [
          _obd(),
          _obd(
            pid: '0110',
            value: 12.5,
            unit: 'км/ч, тест',
            demo: true,
            source: 'demo_obd',
          ),
        ],
      );
      final lines = csv.trimRight().split('\n');
      expect(
        lines.first,
        'ts_utc_ms,time_utc,source,metric,value,unit,quality,demo,trip_id',
      );
      expect(lines.length, greaterThan(20));

      // Only accepted locations appear (rejected lat=2.0 is absent).
      expect(csv, isNot(contains('2.000000')));
      expect(
        csv,
        contains(
          '1700000001000,2023-11-14T22:13:21.000Z,gps,latitude,55.750000,deg,accuracy_4.5m,0,7',
        ),
      );
      expect(
        csv,
        contains(
          '1700000001000,2023-11-14T22:13:21.000Z,gps,longitude,37.620000,deg,accuracy_4.5m,0,7',
        ),
      );
      expect(csv, contains(',altitude,150.000000,m,accuracy_4.5m,0,7'));
      expect(csv, contains(',speed_gps,36.000000,km/h,accuracy_4.5m,0,7'));
      expect(csv, contains(',speed_accuracy,0.400000,m/s,accuracy_4.5m,0,7'));
      expect(csv, contains(',heading,90.000000,deg,accuracy_4.5m,0,7'));
      expect(csv, contains(',distance_delta,11.100000,m,accuracy_4.5m,0,7'));
      expect(csv, contains(',segment,0,index,accuracy_4.5m,0,7'));

      expect(csv, contains(',speed_derived,28.800000,km/h,accuracy_4.5m,0,7'));

      // Motion batches: calibrated vs uncalibrated quality and demo marker.
      expect(
        csv,
        contains(
          '1700000001000,2023-11-14T22:13:21.000Z,imu,frames,25,count,batch_1000ms,0,7',
        ),
      );
      expect(
        csv,
        contains(',imu,max_longitudinal,0.310000,g,calibrated_0.87,0,7'),
      );
      expect(
        csv,
        contains(',imu,min_longitudinal,-0.420000,g,calibrated_0.87,0,7'),
      );
      expect(
        csv,
        contains(',imu,max_lateral_abs,0.280000,g,calibrated_0.87,0,7'),
      );
      expect(
        csv,
        contains(',imu,max_magnitude,0.550000,g,calibrated_0.87,0,7'),
      );
      expect(
        csv,
        contains(
          '1700000005000,2023-11-14T22:13:25.000Z,demo_imu,frames,25,count,batch_1000ms,1,7',
        ),
      );
      // The demo batch has no longitudinal sidelong peaks: those rows are
      // skipped, while its frame count and magnitude still appear.
      expect(csv, isNot(contains(',demo_imu,max_longitudinal')));
      expect(csv, isNot(contains(',demo_imu,min_longitudinal')));
      expect(
        csv,
        contains(',demo_imu,max_magnitude,0.200000,g,uncalibrated_axes,1,7'),
      );

      // OBD sample rows and CSV quoting for values containing commas.
      expect(
        csv,
        contains(
          '1700000002000,2023-11-14T22:13:22.000Z,obd,010C,750.000000,об/мин,valid,0,7',
        ),
      );
      expect(csv, contains('"км/ч, тест"'));
      expect(csv, contains(',demo_obd,0110,12.500000,"км/ч, тест",valid,1,7'));
    });

    test('optional location fields are omitted when null', () {
      final csv = buildTelemetryCsv(
        trip: _trip(),
        locations: [
          _loc(altitude: null, speed: null, heading: null, speedFromGps: false),
        ],
        motionBatches: const [],
        obdSamples: const [],
      );
      expect(csv, isNot(contains(',altitude,')));
      expect(csv, isNot(contains(',speed_gps,')));
      expect(csv, isNot(contains(',speed_derived,')));
      expect(csv, isNot(contains(',heading,')));
      // The base rows (lat, lon, accuracy, speed_accuracy, distance_delta,
      // segment) remain; altitude, speed and heading rows are skipped.
      expect(csv.trimRight().split('\n'), hasLength(1 + 6));
    });

    test('CSV escaping doubles quotes and quotes fields with newlines', () {
      final csv = buildTelemetryCsv(
        trip: _trip(),
        locations: const [],
        motionBatches: const [],
        obdSamples: [_obd(unit: 'a"b\nc')],
      );
      expect(csv, contains('"a""b\nc"'));
    });
  });

  group('maskSensitive', () {
    test('masks VIN-like tokens and keeps short words', () {
      expect(maskSensitive('VIN WBA00000000000001 end'), 'VIN [VIN] end');
      expect(maskSensitive('ELM327 v2.1'), 'ELM327 v2.1');
      expect(maskSensitive('WBA0000000000000'), 'WBA0000000000000');
    });

    test('masks MAC addresses', () {
      expect(maskSensitive('AA:BB:CC:DD:EE:FF'), '[MAC]');
      expect(maskSensitive('11-22-33-44-55-66'), '[MAC]');
    });
  });

  group('ExportService', () {
    late Directory tempDir;
    late AppDatabase db;
    late ExportService service;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('garage_export_test_');
      db = AppDatabase(NativeDatabase.memory());
      service = ExportService(rootDir: () async => tempDir);
    });

    tearDown(() async {
      await db.close();
      if (await tempDir.exists()) await tempDir.delete(recursive: true);
    });

    test(
      'writes GPX, telemetry CSV and masked raw log into exports/',
      () async {
        final trip = _trip();
        final gpx = await service.exportGpx(trip: trip, samples: [_loc()]);
        expect(p.basename(gpx.path), 'trip_7_1700000000000.gpx');
        expect(p.dirname(gpx.path), p.join(tempDir.path, 'exports'));
        expect(await gpx.readAsString(), contains('<gpx version="1.1"'));

        final csv = await service.exportTelemetryCsv(
          trip: trip,
          locations: [_loc()],
          motionBatches: [_motion()],
          obdSamples: [_obd()],
        );
        expect(p.basename(csv.path), 'trip_7_1700000000000_telemetry.csv');
        expect(await csv.readAsString(), contains('ts_utc_ms,time_utc,source'));

        final log = ObdLogBuffer();
        log.add('tx', 'ATH1', tsUtcMs: 1000, monoUs: 0);
        log.add('rx', 'VIN WBA00000000000001', tsUtcMs: 1000, monoUs: 1500);
        final raw = await service.exportRawLog(log, tag: 'demo');
        expect(p.basename(raw.path), startsWith('demo_raw_'));
        expect(p.basename(raw.path), endsWith('.log'));
        final rawText = await raw.readAsString();
        expect(rawText, startsWith('Demyanovsky Garage OBD raw log (masked)'));
        expect(rawText, contains('[VIN]'));
        expect(rawText, isNot(contains('WBA00000000000001')));
        expect(rawText, contains('1.5ms'));
      },
    );

    test('backupDatabase produces a non-empty SQLite file', () async {
      final file = await service.backupDatabase(db);
      expect(p.basename(file.path), startsWith('garage_backup_'));
      expect(p.basename(file.path), endsWith('.sqlite'));
      expect(await file.exists(), isTrue);
      expect(await file.length(), greaterThan(0));
      final head = await file.openRead(0, 15).first;
      expect(String.fromCharCodes(head), 'SQLite format 3');
      expect(buildBackupFileSummary(file), contains(p.basename(file.path)));
      expect(buildBackupFileSummary(file), contains('КБ'));
    });

    test('buildRawLog limits to last entries and marks masked header', () {
      final log = ObdLogBuffer();
      for (var i = 0; i < 5; i++) {
        log.add('tx', '010C', tsUtcMs: 1700000000000 + i, monoUs: i * 1000);
      }
      final full = buildRawLog(log);
      expect(full, startsWith('Demyanovsky Garage OBD raw log (masked)'));
      expect(full.trimRight().split('\n'), hasLength(6));
      final limited = buildRawLog(log, limit: 2);
      final lines = limited.trimRight().split('\n');
      expect(lines, hasLength(3));
      expect(lines[1], contains('3.0ms'));
      expect(lines[2], contains('4.0ms'));
    });
  });
}
