import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../database/app_database.dart';
import '../obd/elm327.dart';
import 'exporters.dart';

/// Local file exports (GPX/CSV/DB backup) and Android share sheet hand-off.
class ExportService {
  ExportService({Future<Directory> Function()? rootDir})
    : _rootDir = rootDir ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _rootDir;

  Future<void> deleteLocalFiles() async {
    final root = await _rootDir();
    for (final name in ['exports', 'parking_photos']) {
      final path = p.join(root.path, name);
      switch (await FileSystemEntity.type(path, followLinks: false)) {
        case FileSystemEntityType.directory:
          await Directory(path).delete(recursive: true);
        case FileSystemEntityType.link:
          await Link(path).delete();
        case FileSystemEntityType.file:
          await File(path).delete();
        default:
          break;
      }
    }
  }

  Future<Directory> _exportsDir() async {
    final root = await _rootDir();
    final dir = Directory(p.join(root.path, 'exports'));
    await dir.create(recursive: true);
    return dir;
  }

  Future<File> exportGpx({
    required Trip trip,
    required List<LocationSample> samples,
  }) async {
    final dir = await _exportsDir();
    final file = File(
      p.join(dir.path, 'trip_${trip.id}_${trip.startedAtUtcMs}.gpx'),
    );
    await file.writeAsString(
      buildGpx(trip: trip, samples: samples),
      flush: true,
    );
    return file;
  }

  Future<File> exportTelemetryCsv({
    required Trip trip,
    required List<LocationSample> locations,
    required List<MotionBatche> motionBatches,
    required List<ObdSample> obdSamples,
  }) async {
    final dir = await _exportsDir();
    final file = File(
      p.join(dir.path, 'trip_${trip.id}_${trip.startedAtUtcMs}_telemetry.csv'),
    );
    await file.writeAsString(
      buildTelemetryCsv(
        trip: trip,
        locations: locations,
        motionBatches: motionBatches,
        obdSamples: obdSamples,
      ),
      flush: true,
    );
    return file;
  }

  Future<File> exportRawLog(ObdLogBuffer log, {String tag = 'obd'}) async {
    final dir = await _exportsDir();
    final file = File(
      p.join(
        dir.path,
        '${tag}_raw_${DateTime.now().toUtc().millisecondsSinceEpoch}.log',
      ),
    );
    await file.writeAsString(buildRawLog(log), flush: true);
    return file;
  }

  Future<File> backupDatabase(AppDatabase db) async {
    final dir = await _exportsDir();
    final file = File(
      p.join(
        dir.path,
        'garage_backup_${DateTime.now().toUtc().millisecondsSinceEpoch}.sqlite',
      ),
    );
    await db.vacuumTo(file);
    return file;
  }

  Future<void> shareFile(File file, {String? text, String? subject}) async {
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], text: text, subject: subject),
    );
  }

  Future<void> shareText(String text, {String? subject}) async {
    await SharePlus.instance.share(ShareParams(text: text, subject: subject));
  }
}

/// Formats the current raw log with timestamps and masks MAC addresses.
String buildRawLog(ObdLogBuffer log, {int limit = 600}) {
  final entries = log.snapshot;
  final start = entries.length > limit ? entries.length - limit : 0;
  final b = StringBuffer('Demyanovsky Garage OBD raw log (masked)\n');
  for (final e in entries.skip(start)) {
    final ts = DateTime.fromMillisecondsSinceEpoch(
      e.tsUtcMs,
      isUtc: true,
    ).toIso8601String();
    final mono = '${(e.monoUs / 1000).toStringAsFixed(1)}ms';
    b.writeln(
      '$ts [$mono] ${e.direction.toUpperCase().padRight(4)} ${maskSensitive(e.text)}',
    );
  }
  return b.toString();
}

final _macLike = RegExp(
  r'(?<![0-9A-Fa-f])(?:[0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}(?![0-9A-Fa-f])',
);

String maskSensitive(String input) {
  return input.replaceAll(_macLike, '[MAC]');
}

String buildBackupFileSummary(File f) =>
    '${p.basename(f.path)} · ${(f.lengthSync() / 1024).toStringAsFixed(1)} КБ';
