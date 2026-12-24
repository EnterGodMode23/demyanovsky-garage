import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/dependencies.dart';
import '../../core/database/app_database.dart';
import '../../core/recording/export_service.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/format.dart';
import '../../shared/widgets.dart';
import '../garage/garage_cubit.dart';
import '../parking/parking_cubit.dart';
import '../settings/settings_cubit.dart';

Future<void> _pickParkingPhoto(
  BuildContext context,
  int parkingId,
  ImageSource source,
) async {
  final cubit = context.read<ParkingCubit>();
  final messenger = ScaffoldMessenger.of(context);
  try {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 82,
    );
    if (file == null) return;
    final saved = await cubit.attachPhoto(parkingId, file.path);
    if (saved == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Не удалось прикрепить фото')),
      );
    }
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text('Не удалось выбрать фото: $e')),
    );
  }
}

class ParkingScreen extends StatelessWidget {
  const ParkingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final deps = context.read<AppDependencies>();
    final scheme = Theme.of(context).colorScheme;
    final vehicle = context.watch<GarageCubit>().state.vehicle;
    final demo = context.watch<SettingsCubit>().state.demoMode;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.parkingTitle)),
      body: vehicle == null
          ? const EmptyState(
              icon: Icons.directions_car_outlined,
              title: 'Нет активного автомобиля',
              message: 'Создайте профиль автомобиля в гараже, чтобы сохранять места парковки.',
            )
          : BlocBuilder<ParkingCubit, ParkingState>(
              builder: (context, parking) {
                final cubit = context.read<ParkingCubit>();
                final busy =
                    parking.status == ParkingCaptureStatus.loading ||
                    parking.distanceLoading;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
                  children: [
                    if (demo)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 10),
                        child: InfoBanner(
                          color: Color(0xFFF2B24C),
                          icon: Icons.science_outlined,
                          message: 'Демо-режим: координата парковки синтетическая и помечается как ДЕМО.',
                        ),
                      ),
                    AppCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.local_parking,
                                color: scheme.secondary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Зафиксировать место парковки',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Одно нажатие запрашивает текущую координату и сохраняет её вместе с точностью и временем. Постоянное отслеживание GPS не включается.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  height: 1.4,
                                ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: busy
                                  ? null
                                  : () => cubit.captureCurrent(
                                      vehicleId: vehicle.id,
                                      demo: demo,
                                    ),
                              icon:
                                  parking.status == ParkingCaptureStatus.loading
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.my_location),
                              label: Text(
                                parking.status == ParkingCaptureStatus.loading
                                    ? 'Определяем координаты…'
                                    : 'Я припарковался здесь',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (parking.status ==
                            ParkingCaptureStatus.needsLowAccuracyConfirm &&
                        parking.pendingFix != null) ...[
                      const SizedBox(height: 12),
                      AppCard(
                        borderColor: scheme.error.withValues(alpha: 0.5),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.warning_amber_rounded,
                                  color: scheme.error,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Низкая точность координаты',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Текущая точность GPS ${formatAccuracy(parking.pendingFix!.accuracyM)} (хуже ${ParkingCubit.lowAccuracyThresholdM.round()} м). '
                              'Точка может оказаться далеко от реального места. Всё равно сохранить?',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(height: 1.4),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton.tonal(
                                    onPressed: () => cubit.confirmLowAccuracy(
                                      vehicleId: vehicle.id,
                                    ),
                                    child: const Text('Сохранить как есть'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton(
                                  onPressed: cubit.cancelLowAccuracy,
                                  child: const Text('Отмена'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (parking.status == ParkingCaptureStatus.saved) ...[
                      const SizedBox(height: 12),
                      InfoBanner(
                        color: const Color(0xFF4ED6A0),
                        icon: Icons.check_circle_outline,
                        message:
                            'Место парковки сохранено${parking.savedParkingId != null ? ' (№${parking.savedParkingId})' : ''}. Оно появилось в списке ниже.',
                      ),
                    ],
                    if (parking.status == ParkingCaptureStatus.error &&
                        parking.errorMessage != null) ...[
                      const SizedBox(height: 12),
                      InfoBanner(
                        color: scheme.error,
                        icon: Icons.error_outline,
                        message: parking.errorMessage!,
                        actionLabel: 'Настройки',
                        onAction: deps.location.openAppSettings,
                      ),
                    ],
                    if (parking.errorMessage != null &&
                        parking.status != ParkingCaptureStatus.error)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: InfoBanner(
                          color: scheme.error,
                          icon: Icons.error_outline,
                          message: parking.errorMessage!,
                        ),
                      ),
                    const SectionHeader(title: 'Сохранённые парковки'),
                    StreamBuilder<List<ParkingLocation>>(
                      stream: deps.db.watchParking(vehicle.id),
                      builder: (context, snapshot) {
                        final items =
                            snapshot.data ?? const <ParkingLocation>[];
                        if (snapshot.connectionState != ConnectionState.done &&
                            !snapshot.hasData) {
                          return const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        if (items.isEmpty) {
                          return AppCard(
                            child: Row(
                              children: [
                                Icon(
                                  Icons.location_off_outlined,
                                  color: scheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Пока нет сохранённых мест парковки. Нажмите «Я припарковался здесь», когда остановитесь.',
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                          height: 1.35,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        return Column(
                          children: [
                            for (final p in items)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _ParkingCard(
                                  parking: p,
                                  onTap: () => showModalBottomSheet<void>(
                                    context: context,
                                    isScrollControlled: true,
                                    builder: (_) => _ParkingDetailSheet(
                                      parking: p,
                                      demo: demo,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                );
              },
            ),
    );
  }
}

Future<void> _pickPhotoFor(BuildContext context, int parkingId) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Сделать фото'),
            onTap: () => Navigator.of(context).pop(ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Выбрать из галереи'),
            onTap: () => Navigator.of(context).pop(ImageSource.gallery),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (source == null || !context.mounted) return;
  await _pickParkingPhoto(context, parkingId, source);
}

class _ParkingCard extends StatelessWidget {
  const _ParkingCard({required this.parking, required this.onTap});

  final ParkingLocation parking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final db = context.read<AppDependencies>().db;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          StreamBuilder<Attachment?>(
            stream: db.watchLatestAttachment('parking', parking.id, 'photo'),
            builder: (context, snapshot) {
              final path = snapshot.data?.filePath;
              if (path != null && File(path).existsSync()) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(path),
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                  ),
                );
              }
              return Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: scheme.secondary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.local_parking, color: scheme.secondary),
              );
            },
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        formatDateTime(parking.capturedAtUtcMs),
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (parking.demo) const DemoBadge(),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  formatCoordinates(parking.lat, parking.lon),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 2),
                Text(
                  'Точность ${formatAccuracy(parking.accuracyM)}${parking.note != null ? ' · ${parking.note}' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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

class _ParkingDetailSheet extends StatefulWidget {
  const _ParkingDetailSheet({required this.parking, required this.demo});

  final ParkingLocation parking;
  final bool demo;

  @override
  State<_ParkingDetailSheet> createState() => _ParkingDetailSheetState();
}

class _ParkingDetailSheetState extends State<_ParkingDetailSheet> {
  late final TextEditingController _note;
  bool _savingNote = false;

  @override
  void initState() {
    super.initState();
    _note = TextEditingController(text: widget.parking.note ?? '');
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    setState(() => _savingNote = true);
    final ok = await context.read<ParkingCubit>().updateNote(
      widget.parking.id,
      _note.text,
    );
    if (!mounted) return;
    setState(() => _savingNote = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Заметка сохранена' : 'Не удалось сохранить заметку',
        ),
      ),
    );
  }

  Future<void> _copy() async {
    await Clipboard.setData(
      ClipboardData(
        text: formatCoordinates(widget.parking.lat, widget.parking.lon),
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Координаты скопированы')));
  }

  Future<void> _openMaps() async {
    final p = widget.parking;
    final uri = Uri.parse('geo:${p.lat},${p.lon}?q=${p.lat},${p.lon}(Parking)');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      await launchUrl(
        Uri.parse(
          'https://www.openstreetmap.org/?mlat=${p.lat}&mlon=${p.lon}#map=18/${p.lat}/${p.lon}',
        ),
        mode: LaunchMode.externalApplication,
      );
    }
  }

  Future<void> _share() async {
    final p = widget.parking;
    final text =
        'Парковка${p.note != null && p.note!.isNotEmpty ? ' (${p.note})' : ''}\n'
        '${formatCoordinates(p.lat, p.lon)}\n'
        'Точность ${formatAccuracy(p.accuracyM)} · ${formatDateTime(p.capturedAtUtcMs)}${p.demo ? ' · ДЕМО' : ''}\n'
        'https://www.openstreetmap.org/?mlat=${p.lat}&mlon=${p.lon}#map=18/${p.lat}/${p.lon}';
    try {
      await context.read<ExportService>().shareText(
        text,
        subject: 'Место парковки',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Не удалось поделиться: $e')));
      }
    }
  }

  Future<void> _measure() async {
    await context.read<ParkingCubit>().measureDistanceTo(
      parking: widget.parking,
      demo: widget.demo,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final db = context.read<AppDependencies>().db;
    final p = widget.parking;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.82,
          maxChildSize: 0.94,
          minChildSize: 0.5,
          builder: (context, controller) {
            return ListView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Место парковки',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    if (p.demo) const DemoBadge(),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${formatDateTime(p.capturedAtUtcMs)} · точность ${formatAccuracy(p.accuracyM)} · источник ${p.source == 'demo_gps' ? 'ДЕМО' : 'GPS'}',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 14),
                _ParkingMap(parking: p),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _copy,
                      icon: const Icon(Icons.copy, size: 17),
                      label: const Text('Копировать'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _openMaps,
                      icon: const Icon(Icons.map_outlined, size: 17),
                      label: const Text('В картах'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _share,
                      icon: const Icon(Icons.share_outlined, size: 17),
                      label: const Text('Поделиться'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.straighten,
                            size: 18,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Расстояние до меня',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          TextButton(
                            onPressed:
                                context
                                    .watch<ParkingCubit>()
                                    .state
                                    .distanceLoading
                                ? null
                                : _measure,
                            child: Text(
                              context.watch<ParkingCubit>().state.distanceM !=
                                      null
                                  ? 'Обновить'
                                  : 'Измерить',
                            ),
                          ),
                        ],
                      ),
                      Builder(
                        builder: (context) {
                          final s = context.watch<ParkingCubit>().state;
                          if (s.distanceLoading) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 4),
                              child: LinearProgressIndicator(),
                            );
                          }
                          if (s.distanceError != null) {
                            return Text(
                              s.distanceError!,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: scheme.error),
                            );
                          }
                          if (s.distanceM == null) {
                            return Text(
                              'Разовое измерение по текущей координате. Постоянное отслеживание GPS не включается.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            );
                          }
                          return Text(
                            s.distanceM! < 1000
                                ? '≈ ${s.distanceM!.round()} м (точность текущего фикса ±${(s.distanceAccuracyM ?? 0).toStringAsFixed(0)} м)'
                                : '≈ ${formatKmFromMeters(s.distanceM!, digits: 2)} км (точность текущего фикса ±${(s.distanceAccuracyM ?? 0).toStringAsFixed(0)} м)',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SectionHeader(title: 'Заметка'),
                TextField(
                  controller: _note,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Например: уровень 2, сектор Б, у колонны',
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.tonalIcon(
                    onPressed: _savingNote ? null : _saveNote,
                    icon: const Icon(Icons.save_outlined, size: 18),
                    label: const Text('Сохранить заметку'),
                  ),
                ),
                const SectionHeader(title: 'Фото'),
                StreamBuilder<Attachment?>(
                  stream: db.watchLatestAttachment('parking', p.id, 'photo'),
                  builder: (context, snapshot) {
                    final path = snapshot.data?.filePath;
                    final exists = path != null && File(path).existsSync();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (exists)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.file(
                                File(path),
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    const SizedBox.shrink(),
                              ),
                            ),
                          ),
                        OutlinedButton.icon(
                          onPressed: () => _pickPhotoFor(context, p.id),
                          icon: const Icon(
                            Icons.add_a_photo_outlined,
                            size: 18,
                          ),
                          label: Text(
                            exists ? 'Заменить фото' : 'Добавить фото',
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ParkingMap extends StatelessWidget {
  const _ParkingMap({required this.parking});

  final ParkingLocation parking;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final point = LatLng(parking.lat, parking.lon);
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: 190,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: point,
            initialZoom: 16,
            backgroundColor: scheme.surfaceContainerHigh,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'dev.demyanovsky.garage',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: point,
                  width: 40,
                  height: 40,
                  child: Container(
                    decoration: BoxDecoration(
                      color: scheme.secondary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.local_parking,
                      color: Colors.white,
                      size: 22,
                    ),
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
      ),
    );
  }
}
