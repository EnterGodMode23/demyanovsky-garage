import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/dependencies.dart';
import '../../core/database/app_database.dart';
import '../../core/motion/motion.dart';
import '../../core/recording/export_service.dart';
import '../../shared/format.dart';
import '../../shared/widgets.dart';

class _TripData {
  _TripData({
    required this.trip,
    required this.locations,
    required this.motionBatches,
    required this.obdSamples,
  });

  final Trip trip;
  final List<LocationSample> locations;
  final List<MotionBatche> motionBatches;
  final List<ObdSample> obdSamples;
}

class TripDetailScreen extends StatefulWidget {
  const TripDetailScreen({super.key, required this.tripId});

  final int tripId;

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  late Future<_TripData?> _future;
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_TripData?> _load() async {
    final db = context.read<AppDependencies>().db;
    final trip = await db.trip(widget.tripId);
    if (trip == null) return null;
    final locations = await db.locationSamplesFor(trip.id);
    final motionBatches = await db.motionBatchesFor(trip.id);
    final obdSamples = await db.obdSamplesFor(trip.id);
    return _TripData(
      trip: trip,
      locations: locations,
      motionBatches: motionBatches,
      obdSamples: obdSamples,
    );
  }

  Future<void> _exportGpx(_TripData data) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    final exports = context.read<ExportService>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await exports.exportGpx(
        trip: data.trip,
        samples: data.locations,
      );
      await exports.shareFile(
        file,
        subject: 'GPX поездки #${data.trip.id}',
        text: 'GPX-трек поездки #${data.trip.id} (Demyanovsky Garage)',
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Не удалось экспортировать GPX: $e')),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _exportCsv(_TripData data) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    final exports = context.read<ExportService>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await exports.exportTelemetryCsv(
        trip: data.trip,
        locations: data.locations,
        motionBatches: data.motionBatches,
        obdSamples: data.obdSamples,
      );
      await exports.shareFile(
        file,
        subject: 'CSV телеметрии поездки #${data.trip.id}',
        text: 'Телеметрия поездки #${data.trip.id} (Demyanovsky Garage)',
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Не удалось экспортировать CSV: $e')),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_TripData?>(
      future: _future,
      builder: (context, snapshot) {
        final data = snapshot.data;
        return Scaffold(
          appBar: AppBar(title: Text('Поездка #${widget.tripId}')),
          body: snapshot.connectionState != ConnectionState.done
              ? const LoadingView()
              : data == null
              ? EmptyState(
                  icon: Icons.search_off,
                  title: 'Поездка не найдена',
                  message: 'Запись отсутствует в локальной базе данных.',
                  action: OutlinedButton(
                    onPressed: () => context.pop(),
                    child: const Text('Назад'),
                  ),
                )
              : _TripBody(
                  data: data,
                  sharing: _sharing,
                  onGpx: () => _exportGpx(data),
                  onCsv: () => _exportCsv(data),
                ),
        );
      },
    );
  }
}

class _TripBody extends StatelessWidget {
  const _TripBody({
    required this.data,
    required this.sharing,
    required this.onGpx,
    required this.onCsv,
  });

  final _TripData data;
  final bool sharing;
  final VoidCallback onGpx;
  final VoidCallback onCsv;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final trip = data.trip;
    final end = trip.endedAtUtcMs ?? trip.updatedAtUtcMs;
    final durationMs = math.max(0, end - trip.startedAtUtcMs);
    final accepted = data.locations.where((s) => s.accepted).toList()
      ..sort((a, b) => a.tsUtcMs.compareTo(b.tsUtcMs));
    final hasImuLinear = data.motionBatches.any((b) => b.hasLinear);
    final calibrated = data.motionBatches.any((b) => b.calibrated);
    final gpsIncomplete =
        accepted.isEmpty ||
        trip.gapCount > 0 ||
        accepted.first.tsUtcMs - trip.startedAtUtcMs > 6000 ||
        end - accepted.last.tsUtcMs > 6000;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
      children: [
        if (trip.status == 'interrupted')
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InfoBanner(
              color: scheme.error,
              icon: Icons.warning_amber_rounded,
              message:
                  'Поездка сохранена частично (${trip.error ?? 'session_interrupted'}). Трек и графики могут быть неполными.',
            ),
          ),
        if (gpsIncomplete)
          InfoBanner(
            icon: Icons.gps_off,
            message: accepted.isEmpty ? 'GPS-точки отсутствуют.' : 'Трек GPS неполный. Дистанция рассчитана по сохранённым участкам.',
          ),
        AppCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          formatDateTime(trip.startedAtUtcMs),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${formatTime(trip.startedAtUtcMs)} – ${formatTime(end)} · ${formatDurationMs(durationMs)}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  if (trip.demo) const DemoBadge(),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _BigStat(
                      label: 'Дистанция',
                      value: formatKmFromMeters(trip.distanceM, digits: 2),
                      unit: 'км',
                    ),
                  ),
                  Expanded(
                    child: _BigStat(
                      label: 'Средняя в движении',
                      value: formatKmh(trip.movingAvgSpeedKmh),
                      unit: 'км/ч',
                    ),
                  ),
                  Expanded(
                    child: _BigStat(
                      label: 'Максимум',
                      value: formatKmh(
                        trip.maxGpsSpeedKmh > 0
                            ? trip.maxGpsSpeedKmh
                            : trip.maxObdSpeedKmh,
                      ),
                      unit: 'км/ч',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusPill(
                    label: 'GPS точек: ${trip.locationCount}',
                    color: scheme.primary,
                    icon: Icons.gps_fixed,
                    dense: true,
                  ),
                  StatusPill(
                    label: 'Разрывов GPS: ${trip.gapCount}',
                    color: trip.gapCount > 0
                        ? const Color(0xFFF2B24C)
                        : scheme.onSurfaceVariant,
                    icon: Icons.link_off,
                    dense: true,
                  ),
                  StatusPill(
                    label: 'Движение ${formatDurationMs(trip.movingMs)}',
                    color: scheme.onSurfaceVariant,
                    icon: Icons.navigation_outlined,
                    dense: true,
                  ),
                  StatusPill(
                    label: 'Стоянка ${formatDurationMs(trip.stoppedMs)}',
                    color: scheme.onSurfaceVariant,
                    icon: Icons.local_parking,
                    dense: true,
                  ),
                  StatusPill(
                    label: 'Батчей IMU: ${trip.motionBatchCount}',
                    color: scheme.onSurfaceVariant,
                    icon: Icons.screen_rotation_alt,
                    dense: true,
                  ),
                  StatusPill(
                    label: 'OBD отсчётов: ${trip.obdSampleCount}',
                    color: scheme.onSurfaceVariant,
                    icon: Icons.cable,
                    dense: true,
                  ),
                  if (trip.hasObd && trip.maxObdSpeedKmh > 0)
                    StatusPill(
                      label:
                          'Макс. OBD: ${formatKmh(trip.maxObdSpeedKmh)} км/ч',
                      color: scheme.onSurfaceVariant,
                      icon: Icons.speed,
                      dense: true,
                    ),
                ],
              ),
            ],
          ),
        ),
        const SectionHeader(title: 'Маршрут'),
        if (accepted.isEmpty)
          InfoBanner(
            icon: Icons.map_outlined,
            message: trip.hasGps
                ? 'Нет принятых GPS-точек для отображения карты. Проверьте разрешения и качество сигнала.'
                : 'Во время этой поездки GPS-данные не записаны (нет фикса или запись велась без геолокации).',
          )
        else
          _RouteMap(samples: accepted),
        const SectionHeader(title: 'Скорость'),
        if (accepted.length < 2)
          const InfoBanner(
            icon: Icons.show_chart,
            message: 'Недостаточно GPS-точек для графика скорости (нужно минимум две).',
          )
        else
          _SpeedChart(samples: accepted, startUtcMs: trip.startedAtUtcMs),
        const SectionHeader(title: 'Перегрузки IMU'),
        if (data.motionBatches.isEmpty)
          const InfoBanner(
            icon: Icons.screen_rotation_alt,
            message: 'IMU-данные не записаны: датчики недоступны или запись велась без них.',
          )
        else if (!hasImuLinear)
          const InfoBanner(
            icon: Icons.screen_rotation_alt,
            message: 'В записанных IMU-батчах нет линейного ускорения — график перегрузок недоступен.',
          )
        else ...[
          if (!calibrated)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: InfoBanner(
                color: Color(0xFFF2B24C),
                icon: Icons.explore_off,
                message: 'G-метр не был откалиброван: сохранены только магнитуда и сырые оси, продольные/боковые перегрузки не рассчитаны.',
              ),
            ),
          _GMeterChart(
            batches: data.motionBatches,
            startUtcMs: trip.startedAtUtcMs,
            calibrated: calibrated,
          ),
          if (calibrated) _MotionEventsCard(batches: data.motionBatches),
        ],
        const SectionHeader(title: 'OBD-данные'),
        if (data.obdSamples.isEmpty)
          InfoBanner(
            icon: Icons.cable,
            message: trip.hasObd
                ? 'OBD-отсчёты не найдены в базе для этой поездки.'
                : 'Поездка записана без OBD-адаптера. GPS и IMU записывались независимо.',
          )
        else
          _ObdSummaryCard(samples: data.obdSamples),
        const SectionHeader(title: 'Экспорт'),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: sharing || accepted.isEmpty ? null : onGpx,
                icon: const Icon(Icons.route_outlined),
                label: const Text('GPX'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: sharing ? null : onCsv,
                icon: const Icon(Icons.table_chart_outlined),
                label: const Text('CSV телеметрии'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'GPX содержит только принятые GPS-точки; разрывы сигнала разделены на отдельные сегменты. CSV хранит время UTC, источник, единицы и признак ДЕМО.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: scheme.onSurfaceVariant, height: 1.35),
        ),
      ],
    );
  }
}

class _BigStat extends StatelessWidget {
  const _BigStat({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 3),
            Text(
              unit,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ],
    );
  }
}

class _RouteMap extends StatelessWidget {
  const _RouteMap({required this.samples});

  final List<LocationSample> samples;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    var minLat = samples.first.lat,
        maxLat = samples.first.lat,
        minLon = samples.first.lon,
        maxLon = samples.first.lon;
    for (final s in samples) {
      minLat = math.min(minLat, s.lat);
      maxLat = math.max(maxLat, s.lat);
      minLon = math.min(minLon, s.lon);
      maxLon = math.max(maxLon, s.lon);
    }
    final center = LatLng((minLat + maxLat) / 2, (minLon + maxLon) / 2);
    final span = math.max(
      maxLat - minLat,
      (maxLon - minLon) * math.cos(center.latitude * math.pi / 180),
    );
    final zoom = (math.log(360 / math.max(span, 0.0006)) / math.ln2 - 0.9)
        .clamp(3.0, 16.5)
        .toDouble();

    final segments = <int, List<LatLng>>{};
    for (final s in samples) {
      segments.putIfAbsent(s.segment, () => []).add(LatLng(s.lat, s.lon));
    }
    final polylines = <Polyline>[
      for (final entry in segments.entries)
        if (entry.value.length >= 2)
          Polyline(
            points: entry.value,
            color: scheme.primary,
            strokeWidth: 4,
            borderColor: scheme.primary.withValues(alpha: 0.25),
            borderStrokeWidth: 2,
          ),
    ];
    final first = samples.first;
    final last = samples.last;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 280,
        child: Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: center,
                initialZoom: zoom,
                backgroundColor: scheme.surfaceContainerHigh,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'dev.demyanovsky.garage',
                  // Tiles are fetched only while the device is online; the rest of the app works offline.
                ),
                if (polylines.isNotEmpty) PolylineLayer(polylines: polylines),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: LatLng(first.lat, first.lon),
                      width: 30,
                      height: 30,
                      child: _MapPin(
                        color: scheme.tertiary == scheme.primary
                            ? const Color(0xFF4ED6A0)
                            : const Color(0xFF4ED6A0),
                        icon: Icons.play_arrow_rounded,
                      ),
                    ),
                    Marker(
                      point: LatLng(last.lat, last.lon),
                      width: 30,
                      height: 30,
                      child: _MapPin(
                        color: const Color(0xFFFF6B6B),
                        icon: Icons.flag_rounded,
                      ),
                    ),
                  ],
                ),
                SimpleAttributionLayer.singleLink(
                  text: '© OpenStreetMap contributors',
                  backgroundColor: scheme.surface.withValues(alpha: 0.8),
                  foregroundColor: scheme.onSurfaceVariant,
                  onTap: () {
                    launchUrl(
                      Uri.parse('https://www.openstreetmap.org/copyright'),
                      mode: LaunchMode.externalApplication,
                    );
                  },
                ),
              ],
            ),
            Positioned(
              left: 10,
              top: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: scheme.surface.withValues(alpha: 0.86),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Точек: ${samples.length} · сегментов: ${segments.length}',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({required this.color, required this.icon});

  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Icon(icon, size: 16, color: Colors.white),
    );
  }
}

List<FlSpot> _speedSpots(List<LocationSample> samples, int startUtcMs) {
  final spots = <FlSpot>[];
  for (var i = 0; i < samples.length; i++) {
    final s = samples[i];
    double? kmh;
    if (s.speedMps != null && s.speedMps!.isFinite) {
      kmh = s.speedMps! * 3.6;
    } else if (i > 0) {
      final prev = samples[i - 1];
      final dt = (s.tsUtcMs - prev.tsUtcMs) / 1000.0;
      if (dt > 0 && s.segment == prev.segment) {
        kmh = s.distanceDeltaM / dt * 3.6;
      }
    }
    if (kmh == null || !kmh.isFinite || kmh < 0 || kmh > 400) continue;
    spots.add(FlSpot((s.tsUtcMs - startUtcMs) / 1000.0, kmh));
  }
  return spots;
}

class _SpeedChart extends StatelessWidget {
  const _SpeedChart({required this.samples, required this.startUtcMs});

  final List<LocationSample> samples;
  final int startUtcMs;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final spots = _speedSpots(samples, startUtcMs);
    if (spots.length < 2) {
      return const InfoBanner(
        icon: Icons.show_chart,
        message: 'Недостаточно валидных значений скорости для графика.',
      );
    }
    final maxSpeed = spots.map((s) => s.y).reduce(math.max);
    final maxX = spots.map((s) => s.x).reduce(math.max);
    final maxY = math.max(20.0, (maxSpeed / 20).ceil() * 20.0);
    final xInterval = _niceInterval(maxX);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(8, 18, 18, 10),
      child: SizedBox(
        height: 210,
        child: LineChart(
          LineChartData(
            minX: 0,
            maxX: maxX <= 0 ? 1 : maxX,
            minY: 0,
            maxY: maxY,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: maxY / 4,
              getDrawingHorizontalLine: (v) => FlLine(
                color: scheme.outlineVariant.withValues(alpha: 0.6),
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 38,
                  interval: maxY / 4,
                  getTitlesWidget: (value, meta) => SideTitleWidget(
                    meta: meta,
                    child: Text(
                      '${value.round()}',
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 26,
                  interval: xInterval,
                  getTitlesWidget: (value, meta) => SideTitleWidget(
                    meta: meta,
                    child: Text(
                      formatStopwatch((value * 1000).round()),
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
                ),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                curveSmoothness: 0.22,
                preventCurveOverShooting: true,
                color: scheme.primary,
                barWidth: 2.6,
                isStrokeCapRound: true,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  color: scheme.primary.withValues(alpha: 0.14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GMeterChart extends StatelessWidget {
  const _GMeterChart({
    required this.batches,
    required this.startUtcMs,
    required this.calibrated,
  });

  final List<MotionBatche> batches;
  final int startUtcMs;
  final bool calibrated;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxSpots = <FlSpot>[];
    final minSpots = <FlSpot>[];
    final magSpots = <FlSpot>[];
    double? maxLongPeak, minLongPeak;
    for (final b in batches) {
      final x = math.max(0.0, (b.startUtcMs - startUtcMs) / 1000.0);
      if (calibrated && b.calibrated) {
        if (b.maxLongitudinalG != null) {
          maxSpots.add(FlSpot(x, b.maxLongitudinalG!));
          maxLongPeak = maxLongPeak == null
              ? b.maxLongitudinalG
              : math.max(maxLongPeak, b.maxLongitudinalG!);
        }
        if (b.minLongitudinalG != null) {
          minSpots.add(FlSpot(x, b.minLongitudinalG!));
          minLongPeak = minLongPeak == null
              ? b.minLongitudinalG
              : math.min(minLongPeak, b.minLongitudinalG!);
        }
      }
      if (b.maxMagnitudeG != null) magSpots.add(FlSpot(x, b.maxMagnitudeG!));
    }
    if (maxSpots.isEmpty && minSpots.isEmpty && magSpots.isEmpty) {
      return const InfoBanner(
        icon: Icons.show_chart,
        message: 'Нет пригодных IMU-батчей для графика.',
      );
    }
    double absMax = 0.5;
    for (final s in [...maxSpots, ...minSpots, ...magSpots]) {
      absMax = math.max(absMax, s.y.abs());
    }
    final bound = (absMax * 1.15 * 2).ceil() / 2;
    final maxX = [
      ...maxSpots,
      ...minSpots,
      ...magSpots,
    ].map((s) => s.x).reduce(math.max);
    final hasBoth = maxSpots.isNotEmpty || minSpots.isNotEmpty;

    LineChartBarData line(
      List<FlSpot> spots,
      Color color, {
      bool dots = true,
    }) => LineChartBarData(
      spots: spots,
      isCurved: false,
      color: color,
      barWidth: 2.2,
      isStrokeCapRound: true,
      dotData: FlDotData(
        show: dots && spots.length <= 40,
        getDotPainter: (spot, percent, bar, index) =>
            FlDotCirclePainter(radius: 2.5, color: color, strokeWidth: 0),
      ),
    );

    return AppCard(
      padding: const EdgeInsets.fromLTRB(8, 18, 18, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: maxX <= 0 ? 1 : maxX,
                minY: -bound,
                maxY: bound,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: bound / 2,
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: scheme.outlineVariant.withValues(alpha: 0.6),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      interval: bound / 2,
                      getTitlesWidget: (value, meta) => SideTitleWidget(
                        meta: meta,
                        child: Text(
                          '${value.toStringAsFixed(1)}g',
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      interval: _niceInterval(maxX),
                      getTitlesWidget: (value, meta) => SideTitleWidget(
                        meta: meta,
                        child: Text(
                          formatStopwatch((value * 1000).round()),
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                  ),
                ),
                lineBarsData: [
                  if (calibrated) line(maxSpots, scheme.primary),
                  if (calibrated) line(minSpots, const Color(0xFFFF6B6B)),
                  if (!hasBoth || !calibrated) line(magSpots, scheme.secondary),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              if (calibrated)
                _LegendDot(
                  color: scheme.primary,
                  label:
                      'макс. продольное (разгон)${maxLongPeak != null ? ': +${maxLongPeak.toStringAsFixed(2)} g' : ''}',
                ),
              if (calibrated)
                _LegendDot(
                  color: const Color(0xFFFF6B6B),
                  label:
                      'мин. продольное (торможение)${minLongPeak != null ? ': ${minLongPeak.toStringAsFixed(2)} g' : ''}',
                ),
              if (!hasBoth || !calibrated)
                _LegendDot(
                  color: scheme.secondary,
                  label: 'магнитуда линейного ускорения',
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _MotionEventsCard extends StatelessWidget {
  const _MotionEventsCard({required this.batches});

  final List<MotionBatche> batches;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final data = [
      for (final b in batches)
        MotionBatchData(
          startUtcMs: b.startUtcMs,
          startMonoUs: b.startMonoUs,
          durationMs: b.durationMs,
          frameCount: b.frameCount,
          packed: b.packedData,
          calibrated: b.calibrated,
          hasAccel: b.hasAccel,
          hasLinear: b.hasLinear,
          hasGyro: b.hasGyro,
          demo: b.demo,
        ),
    ];
    final estimate = MotionAnalyzer.estimate(data);
    if (estimate.events.isEmpty) {
      return const InfoBanner(
        icon: Icons.auto_graph,
        message: 'Заметных перегрузок выше порога не обнаружено.',
      );
    }
    const labels = {
      MotionEventKind.acceleration: (
        'Разгон',
        Icons.trending_up,
        Color(0xFF4ED6A0),
      ),
      MotionEventKind.braking: (
        'Торможение',
        Icons.trending_down,
        Color(0xFFFF6B6B),
      ),
      MotionEventKind.cornering: (
        'Поворот',
        Icons.turn_left,
        Color(0xFFF2B24C),
      ),
    };
    final shown = estimate.events.length > 20
        ? estimate.events.sublist(0, 20)
        : estimate.events;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Оценочные события',
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                StatusPill(
                  label: 'эвристика IMU',
                  color: scheme.onSurfaceVariant,
                  dense: true,
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final e in shown)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(
                      labels[e.kind]!.$2,
                      size: 18,
                      color: labels[e.kind]!.$3,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        labels[e.kind]!.$1,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      '${e.tsUtcMs >= (batches.first.startUtcMs) ? formatStopwatch(e.tsUtcMs - batches.first.startUtcMs) : ''}  ${e.valueG >= 0 ? '+' : ''}${e.valueG.toStringAsFixed(2)} g',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            if (estimate.events.length > shown.length)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Показаны первые ${shown.length} из ${estimate.events.length} событий.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            const SizedBox(height: 6),
            Text(
              'События рассчитаны эвристикой по линейному ускорению с антидребезгом 3 с и не являются точными замерами.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant, height: 1.35),
            ),
          ],
        ),
      ),
    );
  }
}

class _ObdSummaryCard extends StatelessWidget {
  const _ObdSummaryCard({required this.samples});

  final List<ObdSample> samples;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final grouped = <String, List<ObdSample>>{};
    for (final s in samples) {
      if (s.quality != 'valid' || !s.value.isFinite) continue;
      grouped.putIfAbsent(s.pid, () => []).add(s);
    }
    if (grouped.isEmpty) {
      return InfoBanner(
        icon: Icons.cable,
        message:
            'OBD-отсчёты есть (${samples.length}), но нет валидных значений PID для сводки.',
      );
    }
    final entries = grouped.entries.toList()
      ..sort((a, b) => b.value.length.compareTo(a.value.length));
    final shown = entries.take(12).toList();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Сводка по PID (${samples.length} отсчётов)',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (samples.any((s) => s.demo)) const DemoBadge(),
            ],
          ),
          const SizedBox(height: 6),
          for (final e in shown)
            Builder(
              builder: (context) {
                final list = e.value;
                final values = list.map((s) => s.value).toList();
                final avg = values.reduce((a, b) => a + b) / values.length;
                final min = values.reduce(math.min);
                final max = values.reduce(math.max);
                final first = list.first;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              first.name,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '${first.pid} · ${first.source == 'demo_obd' ? 'ДЕМО' : 'OBD'} · ${list.length} отсч. · ${min.toStringAsFixed(1)}…${max.toStringAsFixed(1)} ${first.unit}',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        formatPidValue(avg, first.unit),
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                );
              },
            ),
          if (entries.length > shown.length)
            Text(
              '…и ещё ${entries.length - shown.length} PID (полностью — в CSV).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}

double _niceInterval(double maxX) {
  if (maxX <= 0) return 1;
  final raw = maxX / 4;
  for (final step in const [
    1.0,
    2.0,
    5.0,
    10.0,
    15.0,
    30.0,
    60.0,
    120.0,
    300.0,
    600.0,
    1200.0,
    1800.0,
    3600.0,
  ]) {
    if (step >= raw) return step;
  }
  return 3600;
}
