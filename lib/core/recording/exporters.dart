import 'dart:convert';
import 'dart:typed_data';

import '../database/app_database.dart';

/// GPX 1.1 export. Only accepted fixes are present; each GPS gap starts a new
/// `<trkseg>` so a player/editor never connects across lost signal.
String buildGpx({required Trip trip, required List<LocationSample> samples}) {
  final accepted = samples.where((s) => s.accepted).toList()
    ..sort((a, b) => a.tsUtcMs.compareTo(b.tsUtcMs));
  final b = StringBuffer()
    ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
    ..writeln(
      '<gpx version="1.1" creator="Demyanovsky Garage" xmlns="http://www.topografix.com/GPX/1/1" xmlns:garage="urn:demyanovsky:garage:gpx:1">',
    )
    ..writeln('  <metadata>')
    ..writeln('    <name>${_xml('Поездка #${trip.id}')}</name>')
    ..writeln(
      '    <time>${DateTime.fromMillisecondsSinceEpoch(trip.startedAtUtcMs, isUtc: true).toIso8601String()}</time>',
    )
    ..writeln('  </metadata>')
    ..writeln('  <trk>')
    ..writeln('    <name>${_xml('Поездка #${trip.id}')}</name>')
    ..writeln(
      '    <desc>${trip.demo ? 'Демо-данные' : 'Запись Demyanovsky Garage'}</desc>',
    );
  if (accepted.isNotEmpty) {
    var currentSegment = accepted.first.segment;
    b.writeln('    <trkseg>');
    for (final s in accepted) {
      if (s.segment != currentSegment) {
        b.writeln('    </trkseg>');
        b.writeln('    <trkseg>');
        currentSegment = s.segment;
      }
      b.writeln('      <trkpt lat="${_coord(s.lat)}" lon="${_coord(s.lon)}">');
      if (s.altitudeM != null) {
        b.writeln('        <ele>${s.altitudeM!.toStringAsFixed(2)}</ele>');
      }
      b.writeln(
        '        <time>${DateTime.fromMillisecondsSinceEpoch(s.tsUtcMs, isUtc: true).toIso8601String()}</time>',
      );
      b.write('        <extensions>');
      if (s.headingDeg != null) {
        b.write(
          '<garage:course>${s.headingDeg!.toStringAsFixed(1)}</garage:course>',
        );
      }
      if (s.speedMps != null) {
        b.write(
          '<garage:speed>${s.speedMps!.toStringAsFixed(2)}</garage:speed>',
        );
      }
      b.writeln(
        '<garage:accuracy>${s.accuracyM.toStringAsFixed(2)}</garage:accuracy><garage:segment>${s.segment}</garage:segment></extensions>',
      );
      b.writeln('      </trkpt>');
    }
    b.writeln('    </trkseg>');
  }
  b
    ..writeln('  </trk>')
    ..writeln('</gpx>');
  return b.toString();
}

String _xml(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&apos;');

String _coord(double v) => v.toStringAsFixed(7);

/// Long-format telemetry CSV: one observation per row with explicit UTC time,
/// source, units, quality and demo marker. Motion is represented by per-batch
/// peaks; raw IMU frames stay in the local binary batches.
String buildTelemetryCsv({
  required Trip trip,
  required List<LocationSample> locations,
  required List<MotionBatche> motionBatches,
  required List<ObdSample> obdSamples,
}) {
  final rows = <List<String>>[
    [
      'ts_utc_ms',
      'time_utc',
      'source',
      'metric',
      'value',
      'unit',
      'quality',
      'demo',
      'trip_id',
    ],
  ];

  String iso(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toIso8601String();

  void add(
    int ts,
    String source,
    String metric,
    Object? value,
    String unit,
    String quality,
    bool demo,
  ) {
    if (value == null) return;
    rows.add([
      '$ts',
      iso(ts),
      source,
      metric,
      value is double ? value.toStringAsFixed(6) : '$value',
      unit,
      quality,
      demo ? '1' : '0',
      '${trip.id}',
    ]);
  }

  for (final s in locations.where((s) => s.accepted)) {
    final q = 'accuracy_${s.accuracyM.toStringAsFixed(1)}m';
    add(s.tsUtcMs, s.source, 'latitude', s.lat, 'deg', q, s.demo);
    add(s.tsUtcMs, s.source, 'longitude', s.lon, 'deg', q, s.demo);
    add(
      s.tsUtcMs,
      s.source,
      'accuracy_horizontal',
      s.accuracyM,
      'm',
      q,
      s.demo,
    );
    if (s.altitudeM != null) {
      add(s.tsUtcMs, s.source, 'altitude', s.altitudeM, 'm', q, s.demo);
    }
    if (s.speedMps != null) {
      add(
        s.tsUtcMs,
        s.source,
        'speed_${s.speedFromGps ? 'gps' : 'derived'}',
        s.speedMps! * 3.6,
        'km/h',
        q,
        s.demo,
      );
    }
    if (s.speedAccuracyMps != null) {
      add(
        s.tsUtcMs,
        s.source,
        'speed_accuracy',
        s.speedAccuracyMps,
        'm/s',
        q,
        s.demo,
      );
    }
    if (s.headingDeg != null) {
      add(s.tsUtcMs, s.source, 'heading', s.headingDeg, 'deg', q, s.demo);
    }
    add(
      s.tsUtcMs,
      s.source,
      'distance_delta',
      s.distanceDeltaM,
      'm',
      q,
      s.demo,
    );
    add(s.tsUtcMs, s.source, 'segment', s.segment, 'index', q, s.demo);
  }

  for (final b in motionBatches) {
    final quality = b.calibrated
        ? 'calibrated_${(b.calibrationQuality ?? 0).toStringAsFixed(2)}'
        : 'uncalibrated_axes';
    final source = b.demo ? 'demo_imu' : 'imu';
    add(
      b.startUtcMs,
      source,
      'frames',
      b.frameCount,
      'count',
      'batch_${b.durationMs}ms',
      b.demo,
    );
    add(
      b.startUtcMs,
      source,
      'max_longitudinal',
      b.maxLongitudinalG,
      'g',
      quality,
      b.demo,
    );
    add(
      b.startUtcMs,
      source,
      'min_longitudinal',
      b.minLongitudinalG,
      'g',
      quality,
      b.demo,
    );
    add(
      b.startUtcMs,
      source,
      'max_lateral_abs',
      b.maxLateralAbsG,
      'g',
      quality,
      b.demo,
    );
    add(
      b.startUtcMs,
      source,
      'max_magnitude',
      b.maxMagnitudeG,
      'g',
      quality,
      b.demo,
    );
  }

  for (final s in obdSamples) {
    add(s.tsUtcMs, s.source, s.pid, s.value, s.unit, s.quality, s.demo);
  }

  final b = StringBuffer();
  for (final row in rows) {
    b.writeln(row.map(_csv).join(','));
  }
  return b.toString();
}

String _csv(String value) {
  if (value.contains(',') ||
      value.contains('"') ||
      value.contains('\n') ||
      value.contains('\r')) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}

Uint8List utf8BytesOf(String text) => Uint8List.fromList(utf8.encode(text));
