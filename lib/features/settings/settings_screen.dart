import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/dependencies.dart';
import '../../core/recording/export_service.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets.dart';
import '../garage/garage_cubit.dart';
import '../recording/trip_recorder_bloc.dart';
import '../settings/settings_cubit.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _backupBusy = false;
  bool _wipeBusy = false;
  String? _backupSummary;

  Future<void> _backup() async {
    if (_backupBusy || _wipeBusy) return;
    setState(() {
      _backupBusy = true;
      _backupSummary = null;
    });
    final deps = context.read<AppDependencies>();
    final exports = context.read<ExportService>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await exports.backupDatabase(deps.db);
      final summary = buildBackupFileSummary(file);
      if (mounted) setState(() => _backupSummary = summary);
      await exports.shareFile(
        file,
        subject: 'Demyanovsky Garage backup',
        text:
            'Локальная резервная копия базы Demyanovsky Garage ($summary). Файл содержит VIN, координаты и телеметрию — храните приватно.',
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Не удалось создать резервную копию: $e')),
      );
    } finally {
      if (mounted) setState(() => _backupBusy = false);
    }
  }

  Future<void> _wipe() async {
    if (_wipeBusy || _backupBusy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Сбросить все данные?'),
        content: const Text(
          'Будут безвозвратно удалены профили автомобилей, пробег, узлы, поездки, GPS-треки, IMU-батчи, OBD-отсчёты, диагностика, парковки, фото и настройки. '
          'Локальные экспорты и копии тоже удалятся. Передайте резервную копию в другое приложение заранее. Действие необратимо.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Удалить всё'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final recorder = context.read<TripRecorderBloc>().state;
    if (recorder.isActive || recorder.isBusy || _backupBusy || _wipeBusy) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Сначала завершите запись или создание копии.'),
        ),
      );
      return;
    }
    setState(() => _wipeBusy = true);
    final deps = context.read<AppDependencies>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await deps.exports.deleteLocalFiles();
      await deps.db.wipeUserData(keepSeedFlag: true);
      if (mounted) {
        setState(() {
          _wipeBusy = false;
          _backupSummary = null;
        });
      }
      messenger.showSnackBar(
        const SnackBar(content: Text('Все локальные данные удалены')),
      );
    } catch (e) {
      if (mounted) setState(() => _wipeBusy = false);
      messenger.showSnackBar(
        SnackBar(content: Text('Не удалось сбросить данные: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final settings = context.watch<SettingsCubit>().state;
    final garage = context.watch<GarageCubit>().state;
    final settingsCubit = context.read<SettingsCubit>();
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
        children: [
          const SectionHeader(title: 'Оформление'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Тема интерфейса',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(Icons.dark_mode_outlined, size: 18),
                      label: Text('Тёмная'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(Icons.light_mode_outlined, size: 18),
                      label: Text('Светлая'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.brightness_auto_outlined, size: 18),
                      label: Text('Система'),
                    ),
                  ],
                  selected: {settings.themeMode},
                  onSelectionChanged: (v) =>
                      settingsCubit.setThemeMode(v.first),
                  showSelectedIcon: false,
                ),
                const SizedBox(height: 8),
                Text(
                  'Тёмная графитовая тема с холодно-синим акцентом включена по умолчанию. Интерфейс на русском; строки подготовлены к локализации.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant, height: 1.35),
                ),
              ],
            ),
          ),
          const SectionHeader(title: 'Демо-режим'),
          AppCard(
            child: Row(
              children: [
                Icon(
                  Icons.science_outlined,
                  color: settings.demoMode
                      ? const Color(0xFFF2B24C)
                      : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Синтетические данные',
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Включает демо-адаптер OBD (DemoObdResponder), синтетические GPS/IMU и демо-парковку. Все такие записи помечаются знаком ДЕМО. По умолчанию выключен.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: settings.demoMode,
                  onChanged: (v) => settingsCubit.setDemoMode(v),
                ),
              ],
            ),
          ),
          const SectionHeader(title: 'Автомобили', trailing: null),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                if (garage.vehicles.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Профилей пока нет. Добавьте автомобиль, чтобы вести пробег, обслуживание и поездки.',
                      ),
                    ),
                  )
                else
                  for (final v in garage.vehicles)
                    ListTile(
                      leading: Icon(
                        v.id == garage.vehicle?.id
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: v.id == garage.vehicle?.id
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                      title: Text(v.name),
                      subtitle: Text('${v.make} ${v.model} · ${v.year}'),
                      trailing: v.id == garage.vehicle?.id
                          ? StatusPill(
                              label: 'активен',
                              color: scheme.primary,
                              dense: true,
                            )
                          : null,
                      onTap: () =>
                          context.read<GarageCubit>().selectVehicle(v.id),
                    ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.add),
                  title: const Text('Добавить автомобиль'),
                  onTap: () => context.push('/vehicle/edit'),
                ),
                if (garage.vehicle != null)
                  ListTile(
                    leading: const Icon(Icons.edit_outlined),
                    title: const Text('Редактировать активный профиль'),
                    onTap: () =>
                        context.push('/vehicle/edit?id=${garage.vehicle!.id}'),
                  ),
              ],
            ),
          ),
          const SectionHeader(title: 'Данные и приватность'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Всё хранится локально в SQLite на устройстве: без аккаунтов, рекламы, аналитики и облачной синхронизации. Интернет нужен только для загрузки тайлов OpenStreetMap на экранах карты.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _backupBusy ? null : _backup,
                    icon: _backupBusy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.backup_outlined),
                    label: Text(
                      _backupBusy
                          ? 'Создаём копию…'
                          : 'Резервная копия базы (SQLite)',
                    ),
                  ),
                ),
                if (_backupSummary != null) ...[
                  const SizedBox(height: 8),
                  InfoBanner(
                    color: const Color(0xFF4ED6A0),
                    icon: Icons.check_circle_outline,
                    message:
                        'Копия готова: $_backupSummary. Она передана в системное меню «Поделиться» и сохранена в приватной папке приложения exports/.',
                  ),
                ],
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _wipeBusy ? null : _wipe,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: scheme.error,
                      side: BorderSide(
                        color: scheme.error.withValues(alpha: 0.5),
                      ),
                    ),
                    icon: _wipeBusy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.delete_forever_outlined),
                    label: Text(_wipeBusy ? 'Удаляем…' : 'Сбросить все данные'),
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader(title: 'Диагностика и разработка'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.terminal),
                  title: const Text('Инженерный экран OBD'),
                  subtitle: const Text(
                    'Протокол, PID, маскированный сырой лог',
                  ),
                  onTap: () => context.push('/engineering'),
                ),
                ListTile(
                  leading: const Icon(Icons.speed),
                  title: const Text('Live-телеметрия'),
                  subtitle: const Text('Подключение ELM327 и живые PID'),
                  onTap: () => context.push('/dashboard'),
                ),
              ],
            ),
          ),
          const SectionHeader(title: 'О приложении'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Demyanovsky Garage',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  'dev.demyanovsky.garage · MVP',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 10),
                Text(
                  'Приватный офлайн-гараж: профиль автомобиля, ручная парковка, Drive Recorder (GPS + IMU + опционально OBD-II), история поездок, карты, графики и экспорт GPX/CSV. '
                  'OBD-часть только читает разрешённые PID и диагностические режимы; запись в ЭБУ и сброс кодов не выполняются.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
                ),
                const SizedBox(height: 10),
                const InfoBanner(
                  color: Color(0xFFF2B24C),
                  icon: Icons.info_outline,
                  message: 'Реальная работа Classic SPP RFCOMM, ELM327 и фоновой записи при выключенном экране зависит от конкретного адаптера и прошивки Android и должна проверяться на физическом устройстве.',
                ),
                const SizedBox(height: 8),
                Text(
                  'Картографические данные © OpenStreetMap contributors (ODbL). Тайлы загружаются с tile.openstreetmap.org по стандартному пользовательскому агенту приложения.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
