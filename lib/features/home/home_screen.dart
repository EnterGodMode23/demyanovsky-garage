import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/dependencies.dart';
import '../../core/database/app_database.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/format.dart';
import '../../shared/widgets.dart';
import '../garage/garage_cubit.dart';
import '../recording/trip_recorder_bloc.dart';
import '../settings/settings_cubit.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _recoveredDismissed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final deps = context.read<AppDependencies>();
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<GarageCubit, GarageState>(
          builder: (context, garage) {
            if (garage.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            final vehicle = garage.vehicle;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'DEMYANOVSKY GARAGE',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: scheme.primary,
                                  letterSpacing: 1.6,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Гараж',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ],
                      ),
                    ),
                    BlocBuilder<SettingsCubit, SettingsState>(
                      builder: (context, s) => s.demoMode
                          ? const Padding(
                              padding: EdgeInsets.only(right: 6),
                              child: DemoBadge(),
                            )
                          : const SizedBox.shrink(),
                    ),
                    IconButton.filledTonal(
                      tooltip: l10n.settingsTitle,
                      onPressed: () => context.push('/settings'),
                      icon: const Icon(Icons.settings_outlined),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                BlocBuilder<SettingsCubit, SettingsState>(
                  builder: (context, s) {
                    if (!s.demoMode) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InfoBanner(
                        color: const Color(0xFFF2B24C),
                        icon: Icons.science_outlined,
                        message: 'Демо-режим включён: GPS, IMU и OBD-данные синтезируются и помечаются как ДЕМО. Отключить можно в настройках.',
                        actionLabel: 'Настройки',
                        onAction: () => context.push('/settings'),
                      ),
                    );
                  },
                ),
                BlocBuilder<TripRecorderBloc, TripRecorderState>(
                  builder: (context, recorder) {
                    final children = <Widget>[];
                    if (recorder.recoveredTrips.isNotEmpty &&
                        !_recoveredDismissed) {
                      children.add(
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _RecoveredBanner(
                            trips: recorder.recoveredTrips,
                            onDismiss: () =>
                                setState(() => _recoveredDismissed = true),
                          ),
                        ),
                      );
                    }
                    if (recorder.isActive) {
                      children.add(
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _ActiveRecordingCard(
                            state: recorder,
                            onTap: () => context.push('/recorder'),
                          ),
                        ),
                      );
                    }
                    return Column(children: children);
                  },
                ),
                if (garage.error != null) ...[
                  InfoBanner(
                    message: garage.error!,
                    color: scheme.error,
                    icon: Icons.error_outline,
                  ),
                  const SizedBox(height: 12),
                ],
                if (vehicle == null)
                  EmptyState(
                    icon: Icons.directions_car_outlined,
                    title: 'Профиль автомобиля не создан',
                    message: 'Добавьте автомобиль, чтобы вести пробег, обслуживание, поездки и диагностику.',
                    action: FilledButton.icon(
                      onPressed: () => context.push('/vehicle/edit'),
                      icon: const Icon(Icons.add),
                      label: const Text('Добавить автомобиль'),
                    ),
                  )
                else ...[
                  if (garage.vehicles.length > 1) ...[
                    SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: garage.vehicles.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, i) {
                          final v = garage.vehicles[i];
                          final selected = v.id == vehicle.id;
                          return ChoiceChip(
                            label: Text(v.name),
                            selected: selected,
                            onSelected: (_) =>
                                context.read<GarageCubit>().selectVehicle(v.id),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  _VehicleCard(vehicle: vehicle, garage: garage),
                  const SizedBox(height: 14),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.45,
                    children: [
                      _ActionTile(
                        icon: Icons.fiber_manual_record,
                        color: scheme.error,
                        title: 'Drive Recorder',
                        subtitle: 'GPS · IMU · OBD',
                        onTap: () => context.push('/recorder'),
                      ),
                      _ActionTile(
                        icon: Icons.local_parking,
                        color: scheme.secondary,
                        title: 'Парковка',
                        subtitle: 'Координаты и заметка',
                        onTap: () => context.push('/parking'),
                      ),
                      _ActionTile(
                        icon: Icons.speed,
                        color: scheme.primary,
                        title: 'Телеметрия OBD',
                        subtitle: 'Live-приборы и графики',
                        onTap: () => context.push('/dashboard'),
                      ),
                      _ActionTile(
                        icon: Icons.monitor_heart_outlined,
                        color: const Color(0xFF4ED6A0),
                        title: 'Диагностика',
                        subtitle: 'Мониторы и коды DTC',
                        onTap: () => context.go('/diagnostics'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _LatestTrip(vehicleId: vehicle.id, db: deps.db),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RecoveredBanner extends StatelessWidget {
  const _RecoveredBanner({required this.trips, required this.onDismiss});

  final List<Trip> trips;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final trip = trips.first;
    return AppCard(
      borderColor: scheme.error.withValues(alpha: 0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: scheme.error, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  trips.length == 1
                      ? 'Восстановлена прерванная поездка'
                      : 'Восстановлено прерванных поездок: ${trips.length}',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Запись была прервана системой (поездка #${trip.id} от ${formatDateTime(trip.startedAtUtcMs)}). '
            'Сохранены только реально записанные данные; недостающие участки не восстановлены.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant, height: 1.35),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonal(
                  onPressed: () => context.push('/trip/${trip.id}'),
                  child: const Text('Открыть поездку'),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(onPressed: onDismiss, child: const Text('Скрыть')),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActiveRecordingCard extends StatelessWidget {
  const _ActiveRecordingCard({required this.state, required this.onTap});

  final TripRecorderState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final snap = state.snapshot;
    return AppCard(
      borderColor: scheme.error.withValues(alpha: 0.45),
      color: scheme.error.withValues(alpha: 0.08),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: scheme.error.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.fiber_manual_record, color: scheme.error),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Идёт запись поездки',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '${formatStopwatch(snap?.elapsedMs ?? 0)} · ${formatKmFromMeters(snap?.distanceM ?? 0, digits: 2)} км · ${snap?.demo == true ? 'ДЕМО' : 'реальные данные'}',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.vehicle, required this.garage});

  final Vehicle vehicle;
  final GarageState garage;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final odometer = garage.odometer;
    return AppCard(
      onTap: () => context.push('/vehicle'),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      scheme.primary.withValues(alpha: 0.28),
                      scheme.secondary.withValues(alpha: 0.12),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: scheme.primary.withValues(alpha: 0.35),
                  ),
                ),
                child: Icon(Icons.directions_car_filled, color: scheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${vehicle.make} ${vehicle.model} · ${vehicle.year}',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (vehicle.vin != null)
                Tooltip(
                  message: 'VIN сохранён локально',
                  child: Icon(
                    Icons.verified_user_outlined,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _VehicleStat(
                  label: 'Пробег',
                  value: formatOdometer(odometer?.odometerKm),
                  icon: Icons.speed_outlined,
                ),
              ),
              Container(
                width: 1,
                height: 36,
                color: scheme.outlineVariant,
                margin: const EdgeInsets.symmetric(horizontal: 12),
              ),
              Expanded(
                child: _VehicleStat(
                  label: 'Двигатель',
                  value: vehicle.engine,
                  icon: Icons.settings_suggest_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${vehicle.transmission} · ${vehicle.drivetrain}',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _VehicleStat extends StatelessWidget {
  const _VehicleStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: scheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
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
          ),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              Icon(
                Icons.arrow_outward,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LatestTrip extends StatelessWidget {
  const _LatestTrip({required this.vehicleId, required this.db});

  final int vehicleId;
  final AppDatabase db;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return StreamBuilder<List<Trip>>(
      stream: db.watchTrips(vehicleId),
      builder: (context, snapshot) {
        final trips = snapshot.data ?? const <Trip>[];
        final finished = trips.where((t) => t.status != 'recording').toList();
        if (finished.isEmpty) return const SizedBox.shrink();
        final trip = finished.first;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Последняя поездка',
              trailing: TextButton(
                onPressed: () => context.go('/trips'),
                child: const Text('Все поездки'),
              ),
            ),
            AppCard(
              onTap: () => context.push('/trip/${trip.id}'),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.route, color: scheme.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              formatDateTimeShort(trip.startedAtUtcMs),
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(width: 8),
                            _TripStatusChip(status: trip.status),
                            if (trip.demo)
                              const Padding(
                                padding: EdgeInsets.only(left: 6),
                                child: DemoBadge(),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${formatKmFromMeters(trip.distanceM, digits: 2)} км · ${formatDurationMs((trip.endedAtUtcMs ?? trip.updatedAtUtcMs) - trip.startedAtUtcMs)} · макс. ${formatKmh(trip.maxGpsSpeedKmh)} км/ч',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TripStatusChip extends StatelessWidget {
  const _TripStatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (label, color) = switch (status) {
      'completed' => ('завершена', scheme.primary),
      'interrupted' => ('прервана', scheme.error),
      'recording' => ('идёт запись', scheme.error),
      _ => (status, scheme.onSurfaceVariant),
    };
    return StatusPill(label: label, color: color, dense: true);
  }
}
