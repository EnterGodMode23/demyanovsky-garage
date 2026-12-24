import 'package:intl/intl.dart';

/// Formatting helpers shared by all screens. All stored times are UTC ms and
/// displayed in the device's local timezone.

String formatKmh(double? kmh, {int digits = 0}) =>
    kmh == null || !kmh.isFinite ? '—' : kmh.toStringAsFixed(digits);

String formatKmFromMeters(double meters, {int digits = 1}) =>
    meters <= 0 ? '0' : (meters / 1000).toStringAsFixed(digits);

String formatDurationMs(int ms) {
  if (ms <= 0) return '0 с';
  final totalSec = ms ~/ 1000;
  final h = totalSec ~/ 3600;
  final m = (totalSec % 3600) ~/ 60;
  final s = totalSec % 60;
  if (h > 0) return '$h ч ${m.toString().padLeft(2, '0')} мин';
  if (m > 0) return '$m мин ${s.toString().padLeft(2, '0')} с';
  return '$s с';
}

String formatStopwatch(int ms) {
  final totalSec = ms < 0 ? 0 : ms ~/ 1000;
  final h = totalSec ~/ 3600;
  final m = (totalSec % 3600) ~/ 60;
  final s = totalSec % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}

String formatDateTime(int utcMs) =>
    DateFormat('dd.MM.yyyy · HH:mm')
        .format(DateTime.fromMillisecondsSinceEpoch(utcMs).toLocal());

String formatDate(int utcMs) =>
    DateFormat('dd.MM.yyyy')
        .format(DateTime.fromMillisecondsSinceEpoch(utcMs).toLocal());

String formatTime(int utcMs) =>
    DateFormat('HH:mm')
        .format(DateTime.fromMillisecondsSinceEpoch(utcMs).toLocal());

String formatDateTimeShort(int utcMs) =>
    DateFormat('dd.MM HH:mm')
        .format(DateTime.fromMillisecondsSinceEpoch(utcMs).toLocal());

String formatG(double? g, {int digits = 2}) =>
    g == null || !g.isFinite ? '—' : '${g.toStringAsFixed(digits)} g';

String formatPidValue(double? value, String unit) {
  if (value == null || !value.isFinite) return '—';
  final abs = value.abs();
  final digits = abs >= 100 ? 0 : (abs >= 10 ? 1 : 2);
  return '${value.toStringAsFixed(digits)} $unit';
}

String formatCoordinates(double lat, double lon) =>
    '${lat.toStringAsFixed(5)}, ${lon.toStringAsFixed(5)}';

String formatAccuracy(double meters) =>
    meters >= 100 ? '±${meters.round()} м' : '±${meters.toStringAsFixed(0)} м';

String formatCostMinor(int? minor) {
  if (minor == null) return '—';
  final major = minor / 100.0;
  return '${NumberFormat('#,##0.##').format(major)} ₽';
}

String formatOdometer(int? km) =>
    km == null ? '—' : '${NumberFormat('#,##0').format(km)} км';
