import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/recording/export_service.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/format.dart';
import '../../shared/widgets.dart';
import '../connection/obd_connection_bloc.dart';
import '../dashboard/telemetry_cubit.dart';

/// Read-only engineering surface: adapter/protocol facts, per-PID scheduler
/// statistics and the raw ELM327 exchange log (masked before export).
class EngineeringScreen extends StatefulWidget {
  const EngineeringScreen({super.key});

  @override
  State<EngineeringScreen> createState() => _EngineeringScreenState();
}

class _EngineeringScreenState extends State<EngineeringScreen> {
  bool _sharing = false;
  bool _showTxRx = false;
  Timer? _refresh;
  int? _lastRevision;

  @override
  void initState() {
    super.initState();
    _refresh = Timer.periodic(const Duration(seconds: 1), (_) {
      final revision = context.read<TelemetryCubit>().state.revision;
      if (revision != _lastRevision) setState(() {});
    });
  }

  @override
  void dispose() {
    _refresh?.cancel();
    super.dispose();
  }

  Future<void> _exportLog() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    final exports = context.read<ExportService>();
    final log = context.read<ObdConnectionBloc>().log;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await exports.exportRawLog(log);
      await exports.shareFile(
        file,
        subject: 'OBD raw log (masked)',
        text: 'Сырой лог OBD: ${buildRawLog(log).split('\n').length} строк',
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Не удалось поделиться логом: $e')),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final conn = context.watch<ObdConnectionBloc>().state;
    final telemetry = context.read<TelemetryCubit>().state;
    _lastRevision = telemetry.revision;
    final scheme = Theme.of(context).colorScheme;
    final log = context.read<ObdConnectionBloc>().log;
    final entries = log.snapshot.reversed.toList();
    final supported = conn.supportedPids.toList()..sort();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Инженерный экран'),
        actions: [
          IconButton(
            tooltip: 'Обновить лог',
            onPressed: () => setState(() {}),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
        children: [
          const InfoBanner(
            icon: Icons.lock_outline,
            message: 'Только чтение. Приложение не отправляет команды записи/сброса в ЭБУ.',
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Сессия адаптера',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (conn.demo) const DemoBadge(),
                  ],
                ),
                const SizedBox(height: 8),
                KeyValueRow(
                  label: 'Статус',
                  value: conn.isConnected ? 'подключён' : conn.status.name,
                ),
                KeyValueRow(
                  label: 'Устройство',
                  value: conn.adapterName ?? '—',
                ),
                KeyValueRow(label: 'Адрес', value: conn.address ?? '—'),
                KeyValueRow(
                  label: 'Версия адаптера',
                  value: conn.adapterVersion ?? '—',
                ),
                KeyValueRow(
                  label: 'Протокол',
                  value: conn.protocolDescription ?? '—',
                ),
                KeyValueRow(
                  label: 'Код протокола',
                  value: conn.protocolCodeRaw ?? '—',
                ),
                KeyValueRow(
                  label: 'Номер протокола',
                  value: conn.protocolNumber?.toString() ?? '—',
                ),
                KeyValueRow(
                  label: 'KWP fallback (ATSP5)',
                  value: conn.kwpFallbackUsed ? 'да' : 'нет',
                ),
                KeyValueRow(
                  label: 'Попыток переподключения',
                  value: '${conn.reconnectAttempt}',
                ),
                KeyValueRow(
                  label: 'Ошибок планировщика',
                  value:
                      '${telemetry.totalErrors} · деградация ${telemetry.degradeLevel}',
                ),
                KeyValueRow(
                  label: 'Сохранённых записей лога',
                  value: '${log.maxEntries} макс · ${entries.length} сейчас',
                ),
              ],
            ),
          ),
          const SectionHeader(title: 'Поддерживаемые PID (mode 01)'),
          if (supported.isEmpty)
            const InfoBanner(
              icon: Icons.info_outline,
              message: 'Битовая маска PID появится после подключения и инициализации адаптера.',
            )
          else
            AppCard(
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final pid in supported)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '01${pid.toRadixString(16).padLeft(2, '0').toUpperCase()}',
                        style: monoStyle(context, size: 11.5),
                      ),
                    ),
                ],
              ),
            ),
          if (telemetry.stats.isNotEmpty) ...[
            const SectionHeader(title: 'Статистика опроса PID'),
            for (final s in telemetry.stats) ...[
              AppCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${s.pid} · ${s.name}',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        StatusPill(
                          label: telemetry.actualHz[s.pid] != null
                              ? '${telemetry.actualHz[s.pid]!.toStringAsFixed(2)} Гц'
                              : '—',
                          color: scheme.primary,
                          dense: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'попыток ${s.attempts} · валидно ${s.valid} · недоступно ${s.unavailable} · ошибок ${s.invalid} · таймаутов ${s.timeouts} · ср. RTT ${s.avgRttMs.toStringAsFixed(0)} мс · посл. статус ${s.lastStatus}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
          SectionHeader(
            title: 'Сырой лог ELM327',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton.icon(
                  onPressed: () => setState(() => _showTxRx = !_showTxRx),
                  icon: Icon(
                    _showTxRx
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 17,
                  ),
                  label: Text(_showTxRx ? 'Скрыть TX/RX' : 'Показать TX/RX'),
                ),
                TextButton.icon(
                  onPressed: _sharing || entries.isEmpty ? null : _exportLog,
                  icon: _sharing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.ios_share, size: 17),
                  label: const Text('Экспорт'),
                ),
              ],
            ),
          ),
          if (entries.isEmpty)
            const InfoBanner(
              icon: Icons.terminal,
              message: 'Лог пуст: подключите адаптер или выполните диагностику, чтобы увидеть обмен командами ELM327.',
            )
          else
            AppCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final e in entries.take(160))
                    if (_showTxRx ||
                        e.direction == 'error' ||
                        e.direction == 'info')
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 1.5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 78,
                              child: Text(
                                formatTime(e.tsUtcMs),
                                style: monoStyle(
                                  context,
                                  size: 10.5,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 46,
                              child: Text(
                                e.direction.toUpperCase(),
                                style: monoStyle(
                                  context,
                                  size: 10.5,
                                  color: switch (e.direction) {
                                    'tx' => scheme.primary,
                                    'rx' => const Color(0xFF4ED6A0),
                                    'error' => scheme.error,
                                    _ => scheme.onSurfaceVariant,
                                  },
                                ),
                              ),
                            ),
                            Expanded(
                              child: SelectableText(
                                maskSensitive(
                                  e.text
                                      .replaceAll('\r', '\\r')
                                      .replaceAll('\n', '\\n'),
                                ),
                                style: monoStyle(context, size: 10.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          if (entries.length > 160)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Показаны последние 160 из ${entries.length} записей. Полный лог доступен в экспорте.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }
}
