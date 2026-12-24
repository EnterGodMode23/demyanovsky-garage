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
  bool _showTxRx = true;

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
        text:
            'РЎС‹СЂРѕР№ Р»РѕРі OBD (VIN Рё MAC Р·Р°РјР°СЃРєРёСЂРѕРІР°РЅС‹): ${buildRawLog(log).split('\n').length} СЃС‚СЂРѕРє',
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'РќРµ СѓРґР°Р»РѕСЃСЊ РїРѕРґРµР»РёС‚СЊСЃСЏ Р»РѕРіРѕРј: $e',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final conn = context.watch<ObdConnectionBloc>().state;
    final telemetry = context.watch<TelemetryCubit>().state;
    final scheme = Theme.of(context).colorScheme;
    final log = context.read<ObdConnectionBloc>().log;
    final entries = log.snapshot.reversed.toList();
    final supported = conn.supportedPids.toList()..sort();
    return Scaffold(
      appBar: AppBar(
        title: const Text('РРЅР¶РµРЅРµСЂРЅС‹Р№ СЌРєСЂР°РЅ'),
        actions: [
          IconButton(
            tooltip: 'РћР±РЅРѕРІРёС‚СЊ Р»РѕРі',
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
            message: 'РўРѕР»СЊРєРѕ С‡С‚РµРЅРёРµ. РџСЂРёР»РѕР¶РµРЅРёРµ РЅРµ РѕС‚РїСЂР°РІР»СЏРµС‚ РєРѕРјР°РЅРґС‹ Р·Р°РїРёСЃРё/СЃР±СЂРѕСЃР° РІ Р­Р‘РЈ. РџРµСЂРµРґ РѕС‚РїСЂР°РІРєРѕР№ Р»РѕРіР° VIN-РїРѕРґРѕР±РЅС‹Рµ СЃС‚СЂРѕРєРё Рё MAC-Р°РґСЂРµСЃР° РјР°СЃРєРёСЂСѓСЋС‚СЃСЏ.',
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
                        'РЎРµСЃСЃРёСЏ Р°РґР°РїС‚РµСЂР°',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (conn.demo) const DemoBadge(),
                  ],
                ),
                const SizedBox(height: 8),
                KeyValueRow(
                  label: 'РЎС‚Р°С‚СѓСЃ',
                  value: conn.isConnected
                      ? 'РїРѕРґРєР»СЋС‡С‘РЅ'
                      : conn.status.name,
                ),
                KeyValueRow(
                  label: 'РЈСЃС‚СЂРѕР№СЃС‚РІРѕ',
                  value: conn.adapterName ?? 'вЂ”',
                ),
                KeyValueRow(label: 'РђРґСЂРµСЃ', value: conn.address ?? 'вЂ”'),
                KeyValueRow(
                  label: 'Р’РµСЂСЃРёСЏ Р°РґР°РїС‚РµСЂР°',
                  value: conn.adapterVersion ?? 'вЂ”',
                ),
                KeyValueRow(
                  label: 'РџСЂРѕС‚РѕРєРѕР»',
                  value: conn.protocolDescription ?? 'вЂ”',
                ),
                KeyValueRow(
                  label: 'РљРѕРґ РїСЂРѕС‚РѕРєРѕР»Р°',
                  value: conn.protocolCodeRaw ?? 'вЂ”',
                ),
                KeyValueRow(
                  label: 'РќРѕРјРµСЂ РїСЂРѕС‚РѕРєРѕР»Р°',
                  value: conn.protocolNumber?.toString() ?? 'вЂ”',
                ),
                KeyValueRow(
                  label: 'KWP fallback (ATSP5)',
                  value: conn.kwpFallbackUsed ? 'РґР°' : 'РЅРµС‚',
                ),
                KeyValueRow(
                  label: 'РџРѕРїС‹С‚РѕРє РїРµСЂРµРїРѕРґРєР»СЋС‡РµРЅРёСЏ',
                  value: '${conn.reconnectAttempt}',
                ),
                KeyValueRow(
                  label: 'РћС€РёР±РѕРє РїР»Р°РЅРёСЂРѕРІС‰РёРєР°',
                  value:
                      '${telemetry.totalErrors} В· РґРµРіСЂР°РґР°С†РёСЏ ${telemetry.degradeLevel}',
                ),
                KeyValueRow(
                  label: 'РЎРѕС…СЂР°РЅС‘РЅРЅС‹С… Р·Р°РїРёСЃРµР№ Р»РѕРіР°',
                  value:
                      '${log.maxEntries} РјР°РєСЃ В· ${entries.length} СЃРµР№С‡Р°СЃ',
                ),
              ],
            ),
          ),
          const SectionHeader(
            title: 'РџРѕРґРґРµСЂР¶РёРІР°РµРјС‹Рµ PID (mode 01)',
          ),
          if (supported.isEmpty)
            const InfoBanner(
              icon: Icons.info_outline,
              message: 'Р‘РёС‚РѕРІР°СЏ РјР°СЃРєР° PID РїРѕСЏРІРёС‚СЃСЏ РїРѕСЃР»Рµ РїРѕРґРєР»СЋС‡РµРЅРёСЏ Рё РёРЅРёС†РёР°Р»РёР·Р°С†РёРё Р°РґР°РїС‚РµСЂР°.',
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
            const SectionHeader(title: 'РЎС‚Р°С‚РёСЃС‚РёРєР° РѕРїСЂРѕСЃР° PID'),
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
                            '${s.pid} В· ${s.name}',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        StatusPill(
                          label: telemetry.actualHz[s.pid] != null
                              ? '${telemetry.actualHz[s.pid]!.toStringAsFixed(2)} Р“С†'
                              : 'вЂ”',
                          color: scheme.primary,
                          dense: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'РїРѕРїС‹С‚РѕРє ${s.attempts} В· РІР°Р»РёРґРЅРѕ ${s.valid} В· РЅРµРґРѕСЃС‚СѓРїРЅРѕ ${s.unavailable} В· РѕС€РёР±РѕРє ${s.invalid} В· С‚Р°Р№РјР°СѓС‚РѕРІ ${s.timeouts} В· СЃСЂ. RTT ${s.avgRttMs.toStringAsFixed(0)} РјСЃ В· РїРѕСЃР». СЃС‚Р°С‚СѓСЃ ${s.lastStatus}',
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
            title: 'РЎС‹СЂРѕР№ Р»РѕРі ELM327',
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
                  label: Text(
                    _showTxRx ? 'РЎРєСЂС‹С‚СЊ TX/RX' : 'РџРѕРєР°Р·Р°С‚СЊ TX/RX',
                  ),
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
                  label: const Text('Р­РєСЃРїРѕСЂС‚'),
                ),
              ],
            ),
          ),
          if (entries.isEmpty)
            const InfoBanner(
              icon: Icons.terminal,
              message: 'Р›РѕРі РїСѓСЃС‚: РїРѕРґРєР»СЋС‡РёС‚Рµ Р°РґР°РїС‚РµСЂ РёР»Рё РІС‹РїРѕР»РЅРёС‚Рµ РґРёР°РіРЅРѕСЃС‚РёРєСѓ, С‡С‚РѕР±С‹ СѓРІРёРґРµС‚СЊ РѕР±РјРµРЅ РєРѕРјР°РЅРґР°РјРё ELM327.',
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
                'РџРѕРєР°Р·Р°РЅС‹ РїРѕСЃР»РµРґРЅРёРµ 160 РёР· ${entries.length} Р·Р°РїРёСЃРµР№. РџРѕР»РЅС‹Р№ Р»РѕРі РґРѕСЃС‚СѓРїРµРЅ РІ СЌРєСЃРїРѕСЂС‚Рµ.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }
}
