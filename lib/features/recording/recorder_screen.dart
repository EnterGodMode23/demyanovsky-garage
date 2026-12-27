import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/dependencies.dart';
import '../../core/database/app_database.dart';
import '../../core/motion/motion.dart';
import '../../core/recording/recording_service.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/format.dart';
import '../../shared/widgets.dart';
import '../garage/garage_cubit.dart';
import '../recording/trip_recorder_bloc.dart';
import '../settings/settings_cubit.dart';

class RecorderScreen extends StatelessWidget {
  const RecorderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.recorderTitle)),
      body: BlocBuilder<TripRecorderBloc, TripRecorderState>(
        builder: (context, recorder) {
          final garage = context.watch<GarageCubit>().state;
          final settings = context.watch<SettingsCubit>().state;
          final deps = context.read<AppDependencies>();
          final vehicle = garage.vehicle;
          final snap = recorder.snapshot;
          final demo = snap?.demo ?? settings.demoMode;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
            children: [
              if (demo)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InfoBanner(
                    color: const Color(0xFFF2B24C),
                    icon: Icons.science_outlined,
                    message: 'Демо-запись: координаты, IMU и OBD синтезируются. Поездка и все её точки будут помечены как ДЕМО.',
                  ),
                ),
              _DemoSwitch(
                enabled: settings.demoMode,
                locked: recorder.isActive,
              ),
              const SizedBox(height: 12),
              _CalibrationCard(
                calibration: deps.recording.calibration,
                onCalibrate: () async {
                  await showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => _CalibrationSheet(demo: settings.demoMode),
                  );
                  if (context.mounted) {
                    // Trigger a rebuild so the calibration card reflects the result.
                    (context as Element).markNeedsBuild();
                  }
                },
              ),
              const SizedBox(height: 16),
              if (vehicle == null && !recorder.isActive)
                EmptyState(
                  icon: Icons.directions_car_outlined,
                  title: 'Сначала добавьте автомобиль',
                  message: 'Запись привязывается к профилю автомобиля. Создайте профиль в гараже и вернитесь сюда.',
                  action: FilledButton.icon(
                    onPressed: () => context.push('/vehicle/edit'),
                    icon: const Icon(Icons.add),
                    label: const Text('Добавить автомобиль'),
                  ),
                )
              else
                switch (recorder.status) {
                  TripRecorderStatus.idle => _IdlePanel(
                    vehicleName: vehicle?.name ?? '—',
                    demo: demo,
                    onStart: () => context.read<TripRecorderBloc>().add(
                      RecorderStarted(vehicleId: vehicle!.id, demo: demo),
                    ),
                  ),
                  TripRecorderStatus.starting => const AppCard(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 28),
                      child: Column(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 14),
                          Text(
                            'Запуск записи: проверка разрешений и GPS…',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  TripRecorderStatus.recording ||
                  TripRecorderStatus.stopping => _RecordingPanel(
                    snapshot: snap,
                    stopping: recorder.status == TripRecorderStatus.stopping,
                    onStop: () => context.read<TripRecorderBloc>().add(
                      const RecorderStopRequested(),
                    ),
                  ),
                  TripRecorderStatus.completed => _CompletedPanel(
                    trip: recorder.completedTrip!,
                    onOpen: () {
                      final id = recorder.completedTripId;
                      if (id != null) {
                        context.read<TripRecorderBloc>().add(
                          const RecorderCompletionConsumed(),
                        );
                        context.push('/trip/$id');
                      }
                    },
                    onDone: () => context.read<TripRecorderBloc>().add(
                      const RecorderCompletionConsumed(),
                    ),
                  ),
                  TripRecorderStatus.error => AppCard(
                    borderColor: Theme.of(context).colorScheme.error
                        .withValues(alpha: 0.5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ошибка записи',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(recorder.errorMessage ?? 'Неизвестная ошибка'),
                        if (recorder.errorCode != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'код: ${recorder.errorCode}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => context.read<TripRecorderBloc>().add(
                            const RecorderErrorDismissed(),
                          ),
                          child: const Text('Понятно'),
                        ),
                      ],
                    ),
                  ),
                },
              const SizedBox(height: 16),
              Text(
                'Запись GPS и IMU не зависит от OBD: при потере адаптера поездка продолжается. Принудительная остановка приложения системой '
                'помечает поездку как прерванную, сохраняя уже записанные данные.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DemoSwitch extends StatelessWidget {
  const _DemoSwitch({required this.enabled, required this.locked});

  final bool enabled;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        children: [
          Icon(
            Icons.science_outlined,
            size: 20,
            color: enabled ? const Color(0xFFF2B24C) : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Демо-режим',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  locked
                      ? 'Нельзя переключить во время записи'
                      : 'Синтетические GPS, IMU и OBD для проверки без поездки',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Switch(
            value: enabled,
            onChanged: locked
                ? null
                : (v) => context.read<SettingsCubit>().setDemoMode(v),
          ),
        ],
      ),
    );
  }
}

class _CalibrationCard extends StatelessWidget {
  const _CalibrationCard({
    required this.calibration,
    required this.onCalibrate,
  });

  final MotionCalibration? calibration;
  final VoidCallback onCalibrate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cal = calibration;
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: (cal != null ? scheme.primary : scheme.error).withValues(
                alpha: 0.13,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              cal != null ? Icons.explore : Icons.explore_off,
              color: cal != null ? scheme.primary : scheme.error,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'G-метр / IMU',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  cal != null
                      ? 'Калибровка выполнена · качество ${(cal.quality * 100).round()}% · ${_directionHint(cal.direction)}'
                      : 'Не откалиброван: пишутся только сырые оси, G-значения недоступны',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant, height: 1.3),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: onCalibrate,
            child: Text(cal == null ? 'Калибровка' : 'Изменить'),
          ),
        ],
      ),
    );
  }
}

String _directionHint(ForwardDirection d) => switch (d) {
  ForwardDirection.top => 'верх телефона вперёд',
  ForwardDirection.bottom => 'низ телефона вперёд',
  ForwardDirection.left => 'левый край вперёд',
  ForwardDirection.right => 'правый край вперёд',
};

class _IdlePanel extends StatelessWidget {
  const _IdlePanel({
    required this.vehicleName,
    required this.demo,
    required this.onStart,
  });

  final String vehicleName;
  final bool demo;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.fiber_manual_record, color: scheme.error, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Готово к записи поездки',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (demo) const DemoBadge(),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Автомобиль: $vehicleName. Запись стартует вручную и идёт в фоне под управлением foreground-службы Android.',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton.icon(
              onPressed: onStart,
              icon: const Icon(Icons.play_arrow_rounded, size: 28),
              label: Text(demo ? 'Начать демо-запись' : 'Начать запись'),
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordingPanel extends StatelessWidget {
  const _RecordingPanel({
    required this.snapshot,
    required this.stopping,
    required this.onStop,
  });

  final RecordingSnapshot? snapshot;
  final bool stopping;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = snapshot;
    final demo = s?.demo ?? false;
    final hasGps = s?.gpsHasFix ?? false;
    final hasImu = s?.imuAvailable ?? false;
    final calibrated = s?.motionCalibrated ?? false;
    final gpsError = s?.gpsError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          padding: const EdgeInsets.all(20),
          borderColor: scheme.error.withValues(alpha: 0.45),
          child: Column(
            children: [
              Row(
                children: [
                  const _PulsingDot(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      stopping ? 'Останавливаем запись…' : 'Идёт запись',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  if (demo) const DemoBadge(),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                formatStopwatch(s?.elapsedMs ?? 0),
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Начата в ${s?.startedAtUtcMs != null ? formatTime(s!.startedAtUtcMs!) : '—'}',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  StatusPill(
                    label: hasGps
                        ? 'GPS фикс · ${formatAccuracy(s?.gpsAccuracyM ?? 0)}'
                        : 'GPS: поиск фикса…',
                    color: hasGps
                        ? const Color(0xFF4ED6A0)
                        : const Color(0xFFF2B24C),
                    icon: Icons.gps_fixed,
                    dense: true,
                  ),
                  if ((s?.gpsRejectedCount ?? 0) > 0)
                    StatusPill(
                      label: 'отсеяно GPS: ${s!.gpsRejectedCount}',
                      color: const Color(0xFFF2B24C),
                      icon: Icons.filter_alt_outlined,
                      dense: true,
                    ),
                  if ((s?.gapCount ?? 0) > 0)
                    StatusPill(
                      label: 'разрывов GPS: ${s!.gapCount}',
                      color: const Color(0xFFF2B24C),
                      icon: Icons.link_off,
                      dense: true,
                    ),
                  StatusPill(
                    label: hasImu
                        ? (calibrated ? 'IMU ок' : 'IMU: без калибровки')
                        : 'IMU: нет данных',
                    color: hasImu && calibrated
                        ? const Color(0xFF4ED6A0)
                        : const Color(0xFFF2B24C),
                    icon: Icons.screen_rotation_alt,
                    dense: true,
                  ),
                  StatusPill(
                    label: s?.obdBound == true
                        ? 'OBD подключён'
                        : 'OBD не подключён',
                    color: s?.obdBound == true
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                    icon: Icons.cable,
                    dense: true,
                  ),
                  if ((s?.backgroundWarning ?? '') != '')
                    StatusPill(
                      label: 'фон: ограничен',
                      color: const Color(0xFFF2B24C),
                      icon: Icons.battery_alert_outlined,
                      dense: true,
                    )
                  else if (s?.backgroundActive == true)
                    const StatusPill(
                      label: 'фон-служба активна',
                      color: Color(0xFF4ED6A0),
                      icon: Icons.notifications_active_outlined,
                      dense: true,
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (gpsError != null && !hasGps)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InfoBanner(
              color: const Color(0xFFF2B24C),
              icon: Icons.gps_off,
              message:
                  'GPS пока недоступен ($gpsError). Запись продолжается; IMU и OBD пишутся независимо.',
            ),
          ),
        if ((s?.backgroundWarning ?? '') != '')
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InfoBanner(
              color: const Color(0xFFF2B24C),
              icon: Icons.battery_alert_outlined,
              message: s!.backgroundWarning!,
            ),
          ),
        if (s?.storageError != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InfoBanner(
              color: scheme.error,
              icon: Icons.storage,
              message: 'Ошибка записи в хранилище: ${s!.storageError}',
            ),
          ),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.55,
          children: [
            MetricCard(
              label: 'Скорость GPS',
              value: formatKmh(s?.gpsSpeedKmh),
              unit: 'км/ч',
              icon: Icons.speed,
              caption: s?.gpsSpeedKmh == null
                  ? 'нет данных'
                  : (s?.gpsSpeedFromGps == true
                        ? 'из GNSS'
                        : 'производная по координатам'),
            ),
            MetricCard(
              label: 'Дистанция',
              value: formatKmFromMeters(s?.distanceM ?? 0, digits: 2),
              unit: 'км',
              icon: Icons.route,
            ),
            MetricCard(
              label: 'Средняя в движении',
              value: formatKmh(s?.movingAvgSpeedKmh ?? 0),
              unit: 'км/ч',
              icon: Icons.av_timer,
              caption:
                  'движение ${formatDurationMs(s?.movingMs ?? 0)} · стоянка ${formatDurationMs(s?.stoppedMs ?? 0)}',
            ),
            MetricCard(
              label: 'Точек / батчей IMU',
              value: '${s?.locationCount ?? 0}',
              unit: '/ ${s?.motionBatchCount ?? 0}',
              icon: Icons.storage_outlined,
              caption: 'OBD отсчётов: ${s?.obdSampleCount ?? 0}',
            ),
            MetricCard(
              label: 'Продольное G',
              value: calibrated ? formatG(s?.longitudinalG) : '—',
              unit: calibrated ? 'g' : null,
              icon: Icons.swap_vert,
              accent: (s?.longitudinalG ?? 0) < -0.25
                  ? const Color(0xFFF2B24C)
                  : null,
              caption: calibrated
                  ? (s?.longitudinalG != null
                        ? ((s?.longitudinalG ?? 0) >= 0
                              ? 'разгон'
                              : 'торможение')
                        : 'нет свежих данных')
                  : 'нужна калибровка',
            ),
            MetricCard(
              label: 'Боковое G',
              value: calibrated ? formatG(s?.lateralG) : '—',
              unit: calibrated ? 'g' : null,
              icon: Icons.turn_left,
              caption: calibrated ? 'оценка по осям авто' : 'нужна калибровка',
            ),
            MetricCard(
              label: 'Макс. продольное',
              value: formatG(s?.maxLongitudinalG),
              unit: 'g',
              icon: Icons.trending_up,
              caption: 'разгон за поездку',
            ),
            MetricCard(
              label: 'Мин. продольное',
              value: formatG(s?.minLongitudinalG),
              unit: 'g',
              icon: Icons.trending_down,
              caption: 'торможение за поездку',
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: FilledButton.icon(
            onPressed: stopping ? null : onStop,
            icon: stopping
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.stop_rounded, size: 28),
            label: Text(stopping ? 'Сохраняем поездку…' : 'Остановить запись'),
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
          ),
        ),
      ],
    );
  }
}

class _CompletedPanel extends StatelessWidget {
  const _CompletedPanel({
    required this.trip,
    required this.onOpen,
    required this.onDone,
  });

  final Trip trip;
  final VoidCallback onOpen;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final partial = trip.status == 'interrupted';
    final color = partial ? scheme.error : scheme.primary;
    return AppCard(
      borderColor: color.withValues(alpha: 0.5),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                partial ? Icons.warning_amber : Icons.check_circle,
                color: color,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${partial ? 'Поездка сохранена частично' : 'Поездка сохранена'} · #${trip.id}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (trip.demo) const DemoBadge(),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${formatKmFromMeters(trip.distanceM, digits: 2)} км · ${formatDurationMs((trip.endedAtUtcMs ?? trip.updatedAtUtcMs) - trip.startedAtUtcMs)} · макс. ${formatKmh(trip.maxGpsSpeedKmh)} км/ч (GPS)',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          Text(
            'Точек GPS: ${trip.locationCount} · разрывов: ${trip.gapCount} · батчей IMU: ${trip.motionBatchCount} · OBD отсчётов: ${trip.obdSampleCount}',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: onOpen,
                  child: const Text('Открыть поездку'),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(onPressed: onDone, child: const Text('Готово')),
            ],
          ),
        ],
      ),
    );
  }
}

class _PulsingDot extends StatefulWidget {
  const _PulsingDot();

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.35, end: 1).animate(_controller),
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.error,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// Guided calibration: the phone rests still in the car; the user picks which
/// edge of the phone points forward. Samples raw accelerometer, checks gravity
/// magnitude + stability, then stores the derived basis locally.
class _CalibrationSheet extends StatefulWidget {
  const _CalibrationSheet({required this.demo});

  final bool demo;

  @override
  State<_CalibrationSheet> createState() => _CalibrationSheetState();
}

class _CalibrationSheetState extends State<_CalibrationSheet> {
  final MotionCalibrationCollector _collector = MotionCalibrationCollector(
    minSamples: 25,
    maxStd: 0.6,
  );
  ForwardDirection _direction = ForwardDirection.top;
  StreamSubscription<List<double>>? _rawSub;
  Timer? _tick;
  bool _startedSource = false;
  bool _saving = false;
  String? _error;

  late AppDependencies _deps;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_startedSource) return;
    _startedSource = true;
    _deps = context.read<AppDependencies>();
    // Reuse the running IMU source during an active recording; otherwise
    // start a temporary one for calibration and stop it when leaving.
    final recording = _deps.recording.isRecording;
    if (!recording) {
      unawaited(_deps.motion.start(demo: widget.demo));
    }
    _rawSub = _deps.motion.rawAccel.listen((v) {
      if (!mounted) return;
      _collector.add(v);
    }, onError: (_) {});
    _tick = Timer.periodic(const Duration(milliseconds: 120), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _rawSub?.cancel();
    if (_startedSource && !_deps.recording.isRecording) {
      unawaited(_deps.motion.stop());
    }
    super.dispose();
  }

  Future<void> _save() async {
    final cal = _collector.build(_direction, nowUtcMs: _deps.clock.nowUtcMs());
    if (cal == null) {
      setState(
        () => _error = 'Не удалось построить базис: выбранное направление смотрит вверх или телефон ещё нестабилен.',
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _deps.recording.setCalibration(cal);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Не удалось сохранить калибровку: $e';
        });
      }
    }
  }

  Future<void> _reset() async {
    await _deps.recording.resetCalibration();
    _collector.clear();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ready = _collector.isReady;
    final hasExisting = _deps.recording.calibration != null;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Калибровка G-метра',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                'Положите телефон в держатель или на ровную поверхность в салоне неподвижного автомобиля экраном вверх. '
                'Укажите, какой край телефона смотрит вперёд по ходу движения. Держите телефон неподвижно ~2 секунды.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
              ),
              if (widget.demo) ...[
                const SizedBox(height: 10),
                const InfoBanner(
                  color: Color(0xFFF2B24C),
                  icon: Icons.science_outlined,
                  message: 'Демо-режим: используется синтетический сигнал акселерометра.',
                ),
              ],
              const SizedBox(height: 16),
              Text(
                'Верх телефона смотрит…',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<ForwardDirection>(
                initialValue: _direction,
                items: [
                  for (final d in ForwardDirection.values)
                    DropdownMenuItem(value: d, child: Text(_directionHint(d))),
                ],
                onChanged: (v) =>
                    setState(() => _direction = v ?? ForwardDirection.top),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Стабильность и гравитация',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  StatusPill(
                    label: ready ? 'Готово к сохранению' : 'Собираем данные…',
                    color: ready ? scheme.primary : const Color(0xFFF2B24C),
                    dense: true,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: _collector.stabilityScore,
                  minHeight: 8,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _CalibrationStat(
                      label: '|g| среднее',
                      value: _collector.sampleCount == 0
                          ? '—'
                          : '${_collector.meanMagnitude.toStringAsFixed(2)} м/с²',
                    ),
                  ),
                  Expanded(
                    child: _CalibrationStat(
                      label: 'Выборок',
                      value: '${_collector.sampleCount}',
                    ),
                  ),
                  Expanded(
                    child: _CalibrationStat(label: 'Порог', value: '25'),
                  ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: TextStyle(color: scheme.error)),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  if (hasExisting)
                    TextButton(
                      onPressed: _saving ? null : _reset,
                      child: const Text('Сбросить'),
                    ),
                  const Spacer(),
                  OutlinedButton(
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('Отмена'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _saving || !ready ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check),
                    label: const Text('Сохранить'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalibrationStat extends StatelessWidget {
  const _CalibrationStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
