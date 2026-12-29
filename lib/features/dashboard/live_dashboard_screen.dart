import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:garage_obd_transport/garage_obd_transport.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/obd/bluetooth_permission.dart';
import '../../core/obd/pid.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/format.dart';
import '../../shared/widgets.dart';
import '../connection/obd_connection_bloc.dart';
import '../dashboard/telemetry_cubit.dart';
import '../garage/garage_cubit.dart';
import '../settings/settings_cubit.dart';

class LiveDashboardScreen extends StatefulWidget {
  const LiveDashboardScreen({super.key});

  @override
  State<LiveDashboardScreen> createState() => _LiveDashboardScreenState();
}

class _LiveDashboardScreenState extends State<LiveDashboardScreen>
    with WidgetsBindingObserver {
  List<BondedObdDevice> _devices = const [];
  bool _btEnabled = true;
  bool _loadingDevices = true;
  bool _permissionPermanentlyDenied = false;
  String? _deviceError;
  String? _selectedAddress;
  bool _loadedForDemo = false;
  bool _lastDemo = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _permissionPermanentlyDenied &&
        !_loadingDevices) {
      _loadDevices(_lastDemo);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final demo = context.watch<SettingsCubit>().state.demoMode;
    if (!_loadedForDemo || demo != _lastDemo) {
      _loadedForDemo = true;
      _lastDemo = demo;
      _loadDevices(demo);
    }
  }

  Future<void> _loadDevices(bool demo) async {
    setState(() {
      _loadingDevices = true;
      _deviceError = null;
      _permissionPermanentlyDenied = false;
    });
    try {
      final bloc = context.read<ObdConnectionBloc>();
      final permission = await bloc.requestBluetoothPermission(demo: demo);
      if (!mounted) return;
      if (permission != BluetoothPermissionStatus.granted) {
        setState(() {
          _btEnabled = true;
          _devices = const [];
          _loadingDevices = false;
          _permissionPermanentlyDenied =
              permission == BluetoothPermissionStatus.permanentlyDenied;
          _deviceError = _permissionPermanentlyDenied
              ? 'Доступ к Bluetooth запрещён. Откройте настройки приложения и разрешите «Устройства поблизости».'
              : 'Нужно разрешение на Bluetooth. Разрешите доступ к устройствам поблизости, чтобы найти сопряжённый адаптер.';
        });
        return;
      }
      final enabled = await bloc.bluetoothEnabled(demo: demo);
      if (!mounted) return;
      if (!enabled) {
        setState(() {
          _btEnabled = false;
          _devices = const [];
          _loadingDevices = false;
        });
        return;
      }
      final devices = await bloc.listDevices(demo: demo);
      if (!mounted) return;
      setState(() {
        _btEnabled = true;
        _devices = devices;
        _loadingDevices = false;
        if (_selectedAddress == null ||
            !devices.any((d) => d.address == _selectedAddress)) {
          _selectedAddress = devices.isEmpty ? null : devices.first.address;
        }
      });
    } on TransportException catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingDevices = false;
        _btEnabled = e.code != 'bluetooth_off';
        _devices = const [];
        _deviceError = switch (e.code) {
          'bluetooth_off' => 'bluetooth_off',
          'permission_denied' || 'BLUETOOTH_CONNECT_DENIED' => 'Нет разрешения на Bluetooth. Разрешите «Устройства поблизости» в настройках приложения.',
          _ =>
            'Не удалось получить список устройств: ${e.message.isEmpty ? e.code : e.message}',
        };
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingDevices = false;
        _deviceError = 'Bluetooth недоступен: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final demo = context.watch<SettingsCubit>().state.demoMode;
    final vehicle = context.watch<GarageCubit>().state.vehicle;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dashboardTitle),
        actions: [
          IconButton(
            tooltip: l10n.engineeringTitle,
            onPressed: () => context.push('/engineering'),
            icon: const Icon(Icons.terminal),
          ),
        ],
      ),
      body: BlocBuilder<ObdConnectionBloc, ObdConnectionState>(
        builder: (context, conn) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
            children: [
              if (demo)
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: InfoBanner(
                    color: Color(0xFFF2B24C),
                    icon: Icons.science_outlined,
                    message: 'Демо-режим: используется синтетический ELM327-адаптер и виртуальный автомобиль. Реальный Bluetooth не задействован.',
                  ),
                ),
              _ConnectionCard(
                state: conn,
                demo: demo,
                vehicle: vehicle,
                devices: _devices,
                btEnabled: _btEnabled,
                loadingDevices: _loadingDevices,
                deviceError: _deviceError,
                permissionPermanentlyDenied: _permissionPermanentlyDenied,
                selectedAddress: _selectedAddress,
                onSelect: (addr) => setState(() => _selectedAddress = addr),
                onReload: () => _loadDevices(demo),
                onOpenSettings: () =>
                    context.read<ObdConnectionBloc>().openAppSettings(),
                onConnect: () {
                  final device = _devices
                      .where((d) => d.address == _selectedAddress)
                      .firstOrNull;
                  if (device == null || vehicle == null) return;
                  context.read<ObdConnectionBloc>().add(
                    ConnectRequested(
                      vehicleId: vehicle.id,
                      address: device.address,
                      deviceName: device.name,
                      demo: demo,
                    ),
                  );
                },
                onDisconnect: () => context.read<ObdConnectionBloc>().add(
                  const DisconnectRequested(),
                ),
              ),
              const SectionHeader(title: 'Телеметрия'),
              BlocBuilder<TelemetryCubit, TelemetryState>(
                builder: (context, telemetry) {
                  if (!conn.isConnected) {
                    return InfoBanner(
                      icon: Icons.sensors_off,
                      message: conn.isBusy
                          ? 'Идёт подключение и инициализация адаптера…'
                          : 'Подключите адаптер, чтобы видеть живые PID-значения. Без OBD приложение полностью работоспособно: GPS/IMU-запись и парковка доступны отдельно.',
                    );
                  }
                  if (!telemetry.attached) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (!telemetry.hasAnyValue) {
                    return const InfoBanner(
                      icon: Icons.hourglass_empty,
                      message: 'Адаптер подключён, ожидаем первые валидные ответы ЭБУ. Опрос идёт последовательно с адаптивными интервалами.',
                    );
                  }
                  return _TelemetryBody(
                    state: telemetry,
                    demo: demo,
                    supportedPids: conn.supportedPids,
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

class _ConnectionCard extends StatelessWidget {
  const _ConnectionCard({
    required this.state,
    required this.demo,
    required this.vehicle,
    required this.devices,
    required this.btEnabled,
    required this.loadingDevices,
    required this.deviceError,
    required this.permissionPermanentlyDenied,
    required this.selectedAddress,
    required this.onSelect,
    required this.onReload,
    required this.onOpenSettings,
    required this.onConnect,
    required this.onDisconnect,
  });

  final ObdConnectionState state;
  final bool demo;
  final dynamic vehicle;
  final List<BondedObdDevice> devices;
  final bool btEnabled;
  final bool loadingDevices;
  final String? deviceError;
  final bool permissionPermanentlyDenied;
  final String? selectedAddress;
  final ValueChanged<String> onSelect;
  final VoidCallback onReload;
  final VoidCallback onOpenSettings;
  final VoidCallback onConnect;
  final VoidCallback onDisconnect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (label, color) = switch (state.status) {
      ObdConnectionStatus.disconnected => (
        'Не подключён',
        scheme.onSurfaceVariant,
      ),
      ObdConnectionStatus.connecting => (
        'Подключение к адаптеру…',
        const Color(0xFFF2B24C),
      ),
      ObdConnectionStatus.adapterConnected => (
        'Адаптер отвечает, инициализация…',
        const Color(0xFFF2B24C),
      ),
      ObdConnectionStatus.initializing => (
        'Определение протокола и PID…',
        const Color(0xFFF2B24C),
      ),
      ObdConnectionStatus.connected => ('Подключён', const Color(0xFF4ED6A0)),
      ObdConnectionStatus.reconnecting => (
        'Переподключение…',
        const Color(0xFFF2B24C),
      ),
      ObdConnectionStatus.error => ('Ошибка подключения', scheme.error),
    };
    return AppCard(
      padding: const EdgeInsets.all(18),
      borderColor: state.isConnected
          ? const Color(0xFF4ED6A0).withValues(alpha: 0.4)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  state.isConnected ? Icons.cable : Icons.bluetooth_searching,
                  color: color,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'OBD-II адаптер',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      state.adapterName != null
                          ? '${state.adapterName}${state.address != null ? ' · ${state.address}' : ''}'
                          : 'Classic SPP / ELM327',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (demo) const DemoBadge(),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              StatusPill(
                label: label,
                color: color,
                dense: true,
                icon: state.isConnected ? Icons.check_circle_outline : null,
              ),
              const Spacer(),
              if (state.isConnected &&
                  state.status == ObdConnectionStatus.connected)
                TextButton.icon(
                  onPressed: onDisconnect,
                  icon: const Icon(Icons.link_off, size: 17),
                  label: const Text('Отключить'),
                ),
            ],
          ),
          if (state.errorMessage != null) ...[
            const SizedBox(height: 10),
            InfoBanner(
              color: scheme.error,
              icon: Icons.error_outline,
              message:
                  '${state.errorMessage}${state.errorCode != null ? ' (${state.errorCode})' : ''}',
            ),
          ],
          if (state.isConnected) ...[
            const SizedBox(height: 12),
            _InfoRow(
              label: 'Версия адаптера',
              value: state.adapterVersion ?? '—',
            ),
            _InfoRow(
              label: 'Протокол',
              value:
                  '${state.protocolDescription ?? '—'}${state.protocolCodeRaw != null ? ' · ${state.protocolCodeRaw}' : ''}',
            ),
            _InfoRow(
              label: 'Поддерживаемые PID',
              value: '${state.supportedPids.length}',
            ),
            _InfoRow(
              label: 'KWP2000 fallback (ATSP5)',
              value: state.kwpFallbackUsed ? 'использован' : 'не потребовался',
            ),
            const SizedBox(height: 6),
            Text(
              'Пишутся только разрешённые PID (режим 01) и диагностические запросы 0101/03/07/0A/02. Команды записи в ЭБУ не отправляются.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant, height: 1.35),
            ),
          ] else if (state.isBusy) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
            const SizedBox(height: 6),
            Text(
              'Этапы: RFCOMM-соединение → ATZ/ATE0/ATL0/ATS0 → ATSP0 → проверка протокола → чтение supported PIDs → 0101. '
              'Если ELM не отвечает на команду, выполняется ограниченный переход на ATSP5 (KWP2000).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant, height: 1.35),
            ),
          ] else ...[
            const SizedBox(height: 12),
            if (vehicle == null)
              const InfoBanner(
                icon: Icons.directions_car_outlined,
                message: 'Создайте профиль автомобиля, чтобы привязать к нему адаптер и сеансы подключения.',
              )
            else ...[
              if (loadingDevices)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: LinearProgressIndicator(),
                )
              else if (!btEnabled)
                InfoBanner(
                  color: const Color(0xFFF2B24C),
                  icon: Icons.bluetooth_disabled,
                  message: 'Bluetooth выключен или нет разрешения. Включите Bluetooth и разрешите приложению доступ к устройствам поблизости.',
                  actionLabel: 'Обновить',
                  onAction: onReload,
                )
              else if (deviceError != null)
                InfoBanner(
                  color: scheme.error,
                  icon: Icons.error_outline,
                  message: deviceError!,
                  actionLabel: permissionPermanentlyDenied
                      ? 'Настройки'
                      : 'Повторить',
                  onAction: permissionPermanentlyDenied
                      ? onOpenSettings
                      : onReload,
                )
              else if (devices.isEmpty)
                InfoBanner(
                  icon: Icons.bluetooth_searching,
                  message: demo
                      ? 'Демо-устройство недоступно. Попробуйте обновить список.'
                      : 'Нет сопряжённых устройств. Сопрягите ELM327 в настройках Bluetooth Android, затем обновите список.',
                  actionLabel: 'Обновить',
                  onAction: onReload,
                )
              else ...[
                Text(
                  'Выберите сопряжённый адаптер',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                for (final d in devices)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => onSelect(d.address),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: d.address == selectedAddress
                              ? scheme.primary.withValues(alpha: 0.12)
                              : scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: d.address == selectedAddress
                                ? scheme.primary
                                : scheme.outlineVariant,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              d.address == selectedAddress
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              size: 18,
                              color: d.address == selectedAddress
                                  ? scheme.primary
                                  : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    d.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    d.address,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: selectedAddress == null ? null : onConnect,
                    icon: const Icon(Icons.link),
                    label: const Text('Подключиться'),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Используется только Classic SPP RFCOMM (UUID 00001101-…). BLE/Wi-Fi/USB-адаптеры не поддерживаются.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant, height: 1.3),
                ),
              ],
            ],
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 170,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _TelemetryBody extends StatelessWidget {
  const _TelemetryBody({
    required this.state,
    required this.demo,
    required this.supportedPids,
  });

  final TelemetryState state;
  final bool demo;
  final Set<int> supportedPids;

  String? _caption(PidReading? reading, int pid) {
    return switch (reading?.status) {
      PidStatus.valid => null,
      PidStatus.stale => 'устарело',
      PidStatus.invalid => 'ошибка ответа',
      PidStatus.unavailable => 'нет ответа',
      PidStatus.unsupported => 'не поддерживается',
      null =>
        supportedPids.contains(pid) ? 'ожидаем ответ' : 'ЭБУ не заявил PID',
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rpm = state.readings['010C'];
    final speed = state.readings['010D'];
    final coolant = state.readings['0105'];
    final adapterVoltage = state.readings['ATRV'];
    final voltage = state.readings['0142'] ?? adapterVoltage;
    final history = state.history;
    final rpmHz = state.actualHz['010C'];
    final speedHz = state.actualHz['010D'];
    PidStatus? worst;
    String? worstError;
    for (final r in state.ordered) {
      if (r.status == PidStatus.invalid ||
          r.status == PidStatus.unavailable ||
          r.status == PidStatus.stale) {
        worst = r.status;
        worstError =
            '${r.name}: ${r.status.name}${r.error != null ? ' (${r.error})' : ''}';
        break;
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: MetricCard(
                label: 'Обороты',
                value: rpm != null && rpm.hasValue
                    ? '${(rpm.value ?? 0).round()}'
                    : '—',
                unit: 'об/мин',
                icon: Icons.rotate_right,
                caption: rpm != null && rpm.hasValue
                    ? '${rpmHz == null ? '—' : rpmHz.toStringAsFixed(1)} Гц${rpm.status == PidStatus.stale ? ' · устарело' : ''}'
                    : (rpm?.status.name ?? 'нет данных'),
                accent: rpm?.status == PidStatus.stale
                    ? scheme.onSurfaceVariant
                    : null,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MetricCard(
                label: 'Скорость OBD',
                value: speed != null && speed.hasValue
                    ? '${(speed.value ?? 0).round()}'
                    : '—',
                unit: 'км/ч',
                icon: Icons.speed,
                caption: speed != null && speed.hasValue
                    ? '${speedHz == null ? '—' : speedHz.toStringAsFixed(1)} Гц${speed.status == PidStatus.stale ? ' · устарело' : ''}'
                    : (speed?.status.name ?? 'нет данных'),
                accent: speed?.status == PidStatus.stale
                    ? scheme.onSurfaceVariant
                    : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: MetricCard(
                label: 'ОЖ двигателя',
                value: coolant?.hasValue == true
                    ? '${(coolant!.value ?? 0).round()}'
                    : '—',
                unit: '°C',
                caption: _caption(coolant, 0x05),
                icon: Icons.thermostat,
                accent: coolant?.hasValue == true && (coolant!.value ?? 0) > 105
                    ? const Color(0xFFFF6B6B)
                    : null,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MetricCard(
                label: voltage?.pid == 'ATRV'
                    ? 'Напряжение на адаптере'
                    : 'Напряжение ЭБУ',
                value: voltage?.hasValue == true
                    ? (voltage!.value ?? 0).toStringAsFixed(1)
                    : '—',
                unit: 'В',
                caption: _caption(voltage, 0x42),
                icon: Icons.bolt,
                accent:
                    voltage?.hasValue == true && (voltage!.value ?? 14) < 12.2
                    ? const Color(0xFFF2B24C)
                    : null,
              ),
            ),
          ],
        ),
        if (history.length >= 2) ...[
          const SizedBox(height: 12),
          _HistoryChart(
            title: 'Обороты, об/мин',
            points: [
              for (final p in history)
                if (p.rpm != null)
                  FlSpot((p.tsMs - history.first.tsMs) / 1000.0, p.rpm!),
            ],
            color: scheme.primary,
            unit: 'об/мин',
            minY: 0,
          ),
          const SizedBox(height: 10),
          _HistoryChart(
            title: 'Скорость OBD, км/ч',
            points: [
              for (final p in history)
                if (p.speedKmh != null)
                  FlSpot((p.tsMs - history.first.tsMs) / 1000.0, p.speedKmh!),
            ],
            color: scheme.secondary,
            unit: 'км/ч',
            minY: 0,
            maxY: 160,
          ),
        ],
        if (worst != null) ...[
          const SizedBox(height: 10),
          InfoBanner(
            color: const Color(0xFFF2B24C),
            icon: Icons.filter_alt_outlined,
            message:
                'Не все PID доступны: $worstError. Неподдерживаемые PID исключаются из опроса; устаревшие значения не выдаются за актуальные.',
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Text(
              'Все PID',
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const Spacer(),
            if (demo) const DemoBadge(),
            if (state.totalErrors > 0)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: StatusPill(
                  label:
                      'ошибок: ${state.totalErrors}${state.degradeLevel > 0 ? ' · деградация ${state.degradeLevel}' : ''}',
                  color: const Color(0xFFF2B24C),
                  dense: true,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        for (final r in state.ordered)
          _PidRow(reading: r, hz: state.actualHz[r.pid]),
      ],
    );
  }
}

class _PidRow extends StatelessWidget {
  const _PidRow({required this.reading, this.hz});

  final PidReading reading;
  final double? hz;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final status = reading.status;
    final color = switch (status) {
      PidStatus.valid => scheme.onSurface,
      PidStatus.stale => scheme.onSurfaceVariant,
      PidStatus.unsupported => scheme.onSurfaceVariant.withValues(alpha: 0.55),
      PidStatus.unavailable => scheme.onSurfaceVariant,
      PidStatus.invalid => scheme.error,
    };
    final statusLabel = switch (status) {
      PidStatus.valid =>
        hz != null ? '${hz!.toStringAsFixed(1)} Гц' : 'валидно',
      PidStatus.stale => 'устарело',
      PidStatus.unsupported => 'не поддерж.',
      PidStatus.unavailable => 'нет данных',
      PidStatus.invalid => 'ошибка',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reading.name,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${reading.pid} · $statusLabel',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Text(
              reading.hasValue
                  ? formatPidValue(reading.value, reading.unit)
                  : '—',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryChart extends StatelessWidget {
  const _HistoryChart({
    required this.title,
    required this.points,
    required this.color,
    required this.unit,
    required this.minY,
    this.maxY,
  });

  final String title;
  final List<FlSpot> points;
  final Color color;
  final String unit;
  final double minY;
  final double? maxY;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (points.length < 2) return const SizedBox.shrink();
    final maxX = points.map((p) => p.x).reduce(math.max);
    final dataMax = points.map((p) => p.y).reduce(math.max);
    var top = maxY ?? ((dataMax * 1.15) / 500).ceil() * 500.0;
    if (top <= 0) top = 1;
    final interval = top / 4;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(8, 14, 18, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(
              '$title · ${formatStopwatch((maxX * 1000).round())} окна',
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 150,
            child: LineChart(
              duration: Duration.zero,
              LineChartData(
                minX: 0,
                maxX: maxX <= 0 ? 1 : maxX,
                minY: minY,
                maxY: top,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: interval,
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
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
                  bottomTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 44,
                      interval: interval,
                      getTitlesWidget: (value, meta) => SideTitleWidget(
                        meta: meta,
                        child: Text(
                          value >= 1000
                              ? '${(value / 1000).toStringAsFixed(1)}k'
                              : value.round().toString(),
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: points,
                    color: color,
                    barWidth: 2.2,
                    isCurved: false,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: color.withValues(alpha: 0.10),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
