import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/dependencies.dart';
import '../../core/database/app_database.dart';
import '../../core/obd/diagnostics.dart';
import '../../core/obd/obd_session.dart';
import '../../core/obd/response_parser.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/format.dart';
import '../../shared/widgets.dart';
import '../connection/obd_connection_bloc.dart';
import '../diagnostics/diagnostics_cubit.dart';
import '../garage/garage_cubit.dart';
import '../settings/settings_cubit.dart';

const _monitorNames = <String, String>{
  'misfire': 'Пропуски зажигания',
  'fuel_system': 'Топливная система',
  'components': 'Компоненты',
  'catalyst': 'Катализатор',
  'heated_catalyst': 'Катализатор с подогревом',
  'evap': 'EVAP',
  'secondary_air': 'Вторичный воздух',
  'ac_refrigerant': 'Кондиционер',
  'o2_sensor': 'Датчики кислорода',
  'o2_heater': 'Подогрев датчиков O2',
  'egr': 'EGR',
};

class DiagnosticsScreen extends StatelessWidget {
  const DiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final deps = context.read<AppDependencies>();
    final scheme = Theme.of(context).colorScheme;
    final vehicle = context.watch<GarageCubit>().state.vehicle;
    final demo = context.watch<SettingsCubit>().state.demoMode;
    final conn = context.watch<ObdConnectionBloc>().state;
    final diag = context.watch<DiagnosticsCubit>().state;
    final snap = diag.snapshot;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'OBD-II · РЕЖИМЫ 01/03/07/0A/02',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: scheme.primary,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.diagnosticsTitle,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ],
                  ),
                ),
                if (demo)
                  const Padding(
                    padding: EdgeInsets.only(right: 6),
                    child: DemoBadge(),
                  ),
                IconButton.filledTonal(
                  tooltip: 'Инженерный экран',
                  onPressed: () => context.push('/engineering'),
                  icon: const Icon(Icons.terminal),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Live-телеметрия',
                  onPressed: () => context.push('/dashboard'),
                  icon: const Icon(Icons.speed),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (vehicle == null)
              const EmptyState(
                icon: Icons.directions_car_outlined,
                title: 'Нет активного автомобиля',
                message: 'Диагностика привязывается к профилю автомобиля. Создайте профиль в гараже.',
              )
            else ...[
              AppCard(
                padding: const EdgeInsets.all(18),
                borderColor: conn.isConnected
                    ? const Color(0xFF4ED6A0).withValues(alpha: 0.4)
                    : null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          conn.isConnected
                              ? Icons.check_circle_outline
                              : Icons.cable,
                          color: conn.isConnected
                              ? const Color(0xFF4ED6A0)
                              : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            conn.isConnected
                                ? 'Адаптер подключён: ${conn.adapterName ?? ''}'
                                : 'OBD-адаптер не подключён',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      conn.isConnected
                          ? 'Разовая проверка: мониторы готовности (0101), сохранённые (03), ожидающие (07), постоянные (0A) коды и freeze frame (02). Активный опрос PID приостанавливается на время сканирования.'
                          : 'Сканирование доступно после подключения ELM327 во вкладке Live-телеметрии. GPS/IMU-запись работает и без OBD.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed:
                                !conn.isConnected ||
                                    diag.loading ||
                                    context.read<ObdConnectionBloc>().session ==
                                        null
                                ? null
                                : () {
                                    final session = context
                                        .read<ObdConnectionBloc>()
                                        .session;
                                    if (session == null) return;
                                    context.read<DiagnosticsCubit>().read(
                                      session: session,
                                      vehicleId: vehicle.id,
                                    );
                                  },
                            icon: diag.loading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.health_and_safety_outlined),
                            label: Text(
                              diag.loading ? 'Сканирование…' : 'Сканировать',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        if (conn.isConnected)
                          OutlinedButton(
                            onPressed: diag.loading
                                ? null
                                : () {
                                    context.read<ObdConnectionBloc>().add(
                                      const DisconnectRequested(),
                                    );
                                    context.read<DiagnosticsCubit>().reset();
                                  },
                            child: const Text('Отключить'),
                          ),
                      ],
                    ),
                    if (diag.errorMessage != null) ...[
                      const SizedBox(height: 10),
                      InfoBanner(
                        color: scheme.error,
                        icon: Icons.error_outline,
                        message:
                            '${diag.errorMessage}${diag.errorCode != null ? ' (${diag.errorCode})' : ''}',
                      ),
                    ],
                    if (snap != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Последнее сканирование: ${formatDateTime(snap.tsUtcMs)}',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ],
                ),
              ),
              if (snap != null) ...[
                const SizedBox(height: 12),
                _ScanResult(snapshot: snap),
              ],
              const SectionHeader(title: 'История событий'),
              StreamBuilder<List<DiagnosticEvent>>(
                stream: deps.db.watchDiagnosticEvents(vehicle.id, limit: 40),
                builder: (context, snapshot) {
                  final events = snapshot.data ?? const <DiagnosticEvent>[];
                  if (events.isEmpty) {
                    return const InfoBanner(
                      icon: Icons.history,
                      message: 'Событий диагностики пока нет. История появится после первого сканирования; каждая находка сохраняется локально с отметкой времени.',
                    );
                  }
                  return Column(
                    children: [
                      for (final e in events)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _EventCard(event: e),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 10),
              Text(
                'Приложение только читает данные: команды сброса кодов и записи в ЭБУ не отправляются. Коды DTC расшифровываются по стандартным буквам P/C/B/U.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ScanResult extends StatelessWidget {
  const _ScanResult({required this.snapshot});

  final DiagnosticSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final monitor = snapshot.monitor;
    final stored = snapshot.storedResult;
    final pending = snapshot.pendingResult;
    final permanent = snapshot.permanentResult;
    final partial =
        !stored.ok || !pending.ok || !permanent.ok || monitor == null;
    final total =
        stored.codes.length + pending.codes.length + permanent.codes.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          padding: const EdgeInsets.all(18),
          borderColor: total > 0 || monitor?.milOn == true
              ? scheme.error.withValues(alpha: 0.5)
              : (partial ? scheme.outline : const Color(0xFF4ED6A0)).withValues(
                  alpha: 0.4,
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    total > 0 || monitor?.milOn == true
                        ? Icons.warning_amber_rounded
                        : (partial
                              ? Icons.info_outline
                              : Icons.verified_outlined),
                    color: total > 0 || monitor?.milOn == true
                        ? scheme.error
                        : const Color(0xFF4ED6A0),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      total == 0
                          ? (partial
                                ? 'Диагностика выполнена частично'
                                : 'Кодов неисправностей не найдено')
                          : 'Найдено кодов: $total',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  if (snapshot.demo) const DemoBadge(),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: MetricCard(
                      label: 'MIL (Check Engine)',
                      value: monitor == null
                          ? '—'
                          : (monitor.milOn ? 'ВКЛ' : 'ВЫКЛ'),
                      icon: Icons.miscellaneous_services_outlined,
                      accent: monitor?.milOn == true ? scheme.error : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MetricCard(
                      label: 'Кодов в ЭБУ (0101)',
                      value: monitor == null ? '—' : '${monitor.dtcCount}',
                      icon: Icons.receipt_long_outlined,
                    ),
                  ),
                ],
              ),
              if (snapshot.monitorError != null) ...[
                const SizedBox(height: 10),
                InfoBanner(
                  color: scheme.error,
                  icon: Icons.error_outline,
                  message: '0101: ${snapshot.monitorError}',
                ),
              ],
              if (snapshot.vin != null) ...[
                const SizedBox(height: 10),
                KeyValueRow(label: 'VIN из ЭБУ', value: snapshot.vin!),
              ],
              if (snapshot.protocolDescription.isNotEmpty)
                KeyValueRow(
                  label: 'Протокол',
                  value: snapshot.protocolDescription,
                ),
              if (snapshot.adapterVersion.isNotEmpty)
                KeyValueRow(label: 'Адаптер', value: snapshot.adapterVersion),
            ],
          ),
        ),
        const SectionHeader(title: 'Мониторы готовности'),
        if (monitor == null)
          InfoBanner(
            icon: Icons.monitor_heart_outlined,
            message:
                'Режим 0101 не вернул данные${snapshot.monitorError != null ? ': ${snapshot.monitorError}' : '.'}',
          )
        else
          AppCard(
            child: Column(
              children: [
                for (final item in monitor.items) _MonitorRow(item: item),
              ],
            ),
          ),
        _DtcSection(
          title: 'Сохранённые коды · режим 03',
          result: stored,
          color: scheme.error,
          emptyText: 'Сохранённых кодов нет.',
        ),
        _DtcSection(
          title: 'Ожидающие коды · режим 07',
          result: pending,
          color: const Color(0xFFF2B24C),
          emptyText: 'Ожидающих кодов нет.',
        ),
        _DtcSection(
          title: 'Постоянные коды · режим 0A',
          result: permanent,
          color: scheme.tertiary == scheme.primary
              ? scheme.primary
              : const Color(0xFF8AB4F8),
          emptyText: 'Постоянных кодов нет.',
        ),
        if (snapshot.freezeFrame != null &&
            snapshot.freezeFrame!.isNotEmpty) ...[
          const SectionHeader(title: 'Freeze frame · режим 02'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final e in snapshot.freezeFrame!.entries)
                  KeyValueRow(label: e.key, value: '${e.value}'),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _MonitorRow extends StatelessWidget {
  const _MonitorRow({required this.item});

  final MonitorItem item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final name = _monitorNames[item.key] ?? item.key;
    final (label, color) = !item.supported
        ? ('не поддерживается', scheme.onSurfaceVariant)
        : item.incomplete
        ? ('не завершён', const Color(0xFFF2B24C))
        : ('готов', const Color(0xFF4ED6A0));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            !item.supported
                ? Icons.remove_circle_outline
                : (item.incomplete
                      ? Icons.pending_outlined
                      : Icons.check_circle_outline),
            size: 18,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(name, style: Theme.of(context).textTheme.bodyMedium),
          ),
          StatusPill(label: label, color: color, dense: true),
        ],
      ),
    );
  }
}

class _DtcSection extends StatelessWidget {
  const _DtcSection({
    required this.title,
    required this.result,
    required this.color,
    required this.emptyText,
  });

  final String title;
  final DtcReadResult result;
  final Color color;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title),
        if (result.error == 'service_not_supported')
          const InfoBanner(
            icon: Icons.info_outline,
            message: 'ЭБУ сообщил, что этот режим не поддерживается.',
          )
        else if (!result.ok)
          InfoBanner(
            color: scheme.error,
            icon: Icons.error_outline,
            message: 'Не удалось прочитать режим: ${result.error}',
          )
        else if (result.codes.isEmpty)
          InfoBanner(icon: Icons.check_circle_outline, message: emptyText)
        else
          for (final dtc in result.codes)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                padding: const EdgeInsets.all(14),
                borderColor: color.withValues(alpha: 0.4),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        dtc.code,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: color,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _dtcDescription(dtc),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

const _dtcDescriptions = <String, String>{
  'P0300': 'Случайные пропуски зажигания',
  'P0301': 'Пропуски зажигания в цилиндре 1',
  'P0302': 'Пропуски зажигания в цилиндре 2',
  'P0303': 'Пропуски зажигания в цилиндре 3',
  'P0304': 'Пропуски зажигания в цилиндре 4',
  'P0171': 'Слишком бедная смесь, банк 1',
  'P0172': 'Слишком богатая смесь, банк 1',
  'P0174': 'Слишком бедная смесь, банк 2',
  'P0175': 'Слишком богатая смесь, банк 2',
  'P0420': 'Низкая эффективность катализатора, банк 1',
  'P0430': 'Низкая эффективность катализатора, банк 2',
  'P0101': 'Недостоверный сигнал MAF',
  'P0113': 'Высокий уровень сигнала датчика температуры впуска',
  'P0118': 'Высокий уровень сигнала датчика температуры ОЖ',
  'P0128': 'Температура ОЖ ниже порога термостата',
  'P0335': 'Неисправность датчика положения коленвала',
  'P0340': 'Неисправность датчика положения распредвала',
  'P0442': 'Небольшая утечка в системе EVAP',
  'P0455': 'Большая утечка в системе EVAP',
  'P0500': 'Неисправность датчика скорости',
  'P0505': 'Неисправность регулятора холостого хода',
  'P0700': 'Запрос кодов коробки передач',
  'P0130': 'Некорректный сигнал датчика O2, банк 1, датчик 1',
  'P0131': 'Низкое напряжение датчика O2, банк 1, датчик 1',
  'P0132': 'Высокое напряжение датчика O2, банк 1, датчик 1',
  'P0150': 'Некорректный сигнал датчика O2, банк 2, датчик 1',
  'P0120': 'Неисправность датчика положения дроссельной заслонки',
  'P0220': 'Неисправность датчика положения педали акселератора',
  'P0401': 'Недостаточный поток EGR',
};

String _dtcDescription(DtcCode dtc) {
  final known = _dtcDescriptions[dtc.code];
  if (known != null && known.isNotEmpty) return known;
  final system = switch (dtc.code.isNotEmpty ? dtc.code[0] : 'P') {
    'P' => 'Силовой агрегат (P)',
    'C' => 'Шасси (C)',
    'B' => 'Кузов (B)',
    'U' => 'Сеть (U)',
    _ => 'Код',
  };
  return 'Код $system. Расшифровка зависит от конкретной модели ЭБУ — сверьтесь с сервисной документацией.';
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event});

  final DiagnosticEvent event;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (event.severity) {
      'error' => scheme.error,
      'warning' => const Color(0xFFF2B24C),
      _ => const Color(0xFF4ED6A0),
    };
    final icon = switch (event.severity) {
      'error' => Icons.error_outline,
      'warning' => Icons.warning_amber_rounded,
      _ => Icons.check_circle_outline,
    };
    return AppCard(
      padding: const EdgeInsets.all(14),
      borderColor: color.withValues(alpha: 0.3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        event.title,
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (event.demo) const DemoBadge(),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${formatDateTime(event.tsUtcMs)} · ${event.kind == 'dtc' ? 'код DTC' : 'сканирование'} · ${event.source}',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                if (event.description != null &&
                    event.description!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    event.description!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
