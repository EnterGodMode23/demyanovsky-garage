import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/dependencies.dart';
import '../../core/database/app_database.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/format.dart';
import '../../shared/widgets.dart';
import '../garage/garage_cubit.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final db = context.read<AppDependencies>().db;
    final vehicle = context.watch<GarageCubit>().state.vehicle;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ЖУРНАЛ ПОЕЗДОК',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: scheme.primary,
                                letterSpacing: 1.6,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.tripsTitle,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => context.push('/recorder'),
                    icon: const Icon(
                      Icons.fiber_manual_record,
                      color: Color(0xFFFF6B6B),
                      size: 18,
                    ),
                    label: const Text('Запись'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: vehicle == null
                  ? const EmptyState(
                      icon: Icons.directions_car_outlined,
                      title: 'Нет автомобиля',
                      message: 'Добавьте профиль автомобиля в гараже, чтобы увидеть историю поездок.',
                    )
                  : StreamBuilder<List<Trip>>(
                      stream: db.watchTrips(vehicle.id),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const EmptyState(
                            icon: Icons.error_outline,
                            title: 'Ошибка чтения поездок',
                            message:
                                'Не удалось открыть локальную базу данных.',
                          );
                        }
                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        final trips = snapshot.data!
                            .where((t) => t.status != 'recording')
                            .toList();
                        if (trips.isEmpty) {
                          return EmptyState(
                            icon: Icons.route_outlined,
                            title: 'Поездок пока нет',
                            message: 'Запустите Drive Recorder перед поездкой — приложение запишет GPS-трек, IMU и, при наличии адаптера, OBD-данные.',
                            action: FilledButton.icon(
                              onPressed: () => context.push('/recorder'),
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: const Text('Начать запись'),
                            ),
                          );
                        }
                        return ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                          itemCount: trips.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, i) =>
                              _TripCard(trip: trips[i]),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final end = trip.endedAtUtcMs ?? trip.updatedAtUtcMs;
    final durationMs = end - trip.startedAtUtcMs;
    final (statusLabel, statusColor) = switch (trip.status) {
      'completed' => ('завершена', scheme.primary),
      'interrupted' => ('прервана', scheme.error),
      _ => (trip.status, scheme.onSurfaceVariant),
    };
    final sources = <Widget>[
      if (trip.hasGps) _SourceChip(icon: Icons.gps_fixed, label: 'GPS'),
      if (trip.hasImu)
        _SourceChip(icon: Icons.screen_rotation_alt, label: 'IMU'),
      if (trip.hasObd) _SourceChip(icon: Icons.cable, label: 'OBD'),
    ];
    return AppCard(
      onTap: () => context.push('/trip/${trip.id}'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  formatDateTime(trip.startedAtUtcMs),
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (trip.demo)
                const Padding(
                  padding: EdgeInsets.only(right: 6),
                  child: DemoBadge(),
                ),
              StatusPill(label: statusLabel, color: statusColor, dense: true),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _TripStat(
                  label: 'Дистанция',
                  value: '${formatKmFromMeters(trip.distanceM, digits: 2)} км',
                ),
              ),
              Expanded(
                child: _TripStat(
                  label: 'Время',
                  value: formatDurationMs(durationMs),
                ),
              ),
              Expanded(
                child: _TripStat(
                  label: 'Средняя',
                  value: '${formatKmh(trip.movingAvgSpeedKmh)} км/ч',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ...sources,
              const Spacer(),
              Text(
                'макс. ${formatKmh(trip.maxGpsSpeedKmh > 0 ? trip.maxGpsSpeedKmh : trip.maxObdSpeedKmh)} км/ч',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TripStat extends StatelessWidget {
  const _TripStat({required this.label, required this.value});

  final String label;
  final String value;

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
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _SourceChip extends StatelessWidget {
  const _SourceChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: scheme.onSurfaceVariant),
          const SizedBox(width: 3),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
