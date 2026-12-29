import 'dart:async';

import 'package:garage_obd_transport/garage_obd_transport.dart';

import '../clock.dart';
import 'diagnostics.dart';
import 'elm327.dart';
import 'obd_scheduler.dart';
import 'pid.dart';
import 'response_parser.dart';

enum ObdConnectStage {
  connecting,
  adapterConnected,
  initializing,
  ecuConnected,
}

class ObdConnectException implements Exception {
  const ObdConnectException({
    required this.code,
    required this.message,
    this.stage = 'adapter',
    this.adapterConnected = false,
  });
  final String code;
  final String message;
  final String stage;
  final bool adapterConnected;

  @override
  String toString() => 'ObdConnectException($code): $message';
}

class ObdFailureEvent {
  const ObdFailureEvent(this.code, this.message);
  final String code;
  final String message;
}

class DiagnosticSnapshot {
  DiagnosticSnapshot({
    required this.tsUtcMs,
    required this.monitor,
    required this.monitorError,
    required this.storedResult,
    required this.pendingResult,
    required this.permanentResult,
    required this.vin,
    required this.protocolNumber,
    required this.protocolDescription,
    required this.adapterVersion,
    required this.demo,
    this.freezeFrame,
  });

  final int tsUtcMs;
  final MonitorStatus? monitor;
  final String? monitorError;
  final DtcReadResult storedResult;
  final DtcReadResult pendingResult;
  final DtcReadResult permanentResult;
  final String? vin;
  final int? protocolNumber;
  final String protocolDescription;
  final String adapterVersion;
  final bool demo;
  final Map<String, dynamic>? freezeFrame;

  bool get hasAnyError =>
      monitorError != null ||
      !storedResult.ok ||
      !pendingResult.ok ||
      !permanentResult.ok;

  Map<String, dynamic> toJson({bool includeVin = true}) => {
    'tsUtcMs': tsUtcMs,
    'monitor': monitor?.toJson(),
    'monitorError': monitorError,
    'stored': {
      'codes': storedResult.codes.map((d) => d.code).toList(),
      'error': storedResult.error,
    },
    'pending': {
      'codes': pendingResult.codes.map((d) => d.code).toList(),
      'error': pendingResult.error,
    },
    'permanent': {
      'codes': permanentResult.codes.map((d) => d.code).toList(),
      'error': permanentResult.error,
    },
    if (includeVin) 'vin': vin,
    'protocolNumber': protocolNumber,
    'protocolDescription': protocolDescription,
    'adapterVersion': adapterVersion,
    'demo': demo,
    if (freezeFrame != null) 'freezeFrame': freezeFrame,
  };
}

/// One owner of the live transport, init state, whitelist logging and poller.
class ObdSession {
  ObdSession({
    required this.transport,
    required this.clock,
    this.source = 'obd',
    this.demo = false,
    this.vehicleId,
    ObdLogBuffer? log,
  }) : log = log ?? ObdLogBuffer();

  final ObdTransport transport;
  final AppClock clock;
  final String source;
  final bool demo;
  final ObdLogBuffer log;
  final int? vehicleId;

  final _readings = StreamController<PidReading>.broadcast();
  final _stats = StreamController<ObdSchedulerSnapshot>.broadcast();
  final _failures = StreamController<ObdFailureEvent>.broadcast();

  Elm327Client? _client;
  ElmInitResult? _init;
  List<PidDefinition> _metrics = const [];
  ObdScheduler? _scheduler;
  bool _transportConnected = false;
  bool _ecuConnected = false;
  bool _disposed = false;
  bool _connecting = false;

  Stream<PidReading> get readings => _readings.stream;
  Stream<ObdSchedulerSnapshot> get stats => _stats.stream;
  Stream<ObdFailureEvent> get failures => _failures.stream;

  bool get isAdapterConnected => _transportConnected;
  bool get isEcuConnected => _ecuConnected;
  ElmInitResult? get initResult => _init;
  List<PidDefinition> get metrics => List.unmodifiable(_metrics);
  List<ObdLogEntry> get logEntries => log.snapshot;
  bool get isPolling => _scheduler?.isRunning ?? false;
  ObdSchedulerSnapshot get schedulerSnapshot =>
      _scheduler?.snapshot ??
      ObdSchedulerSnapshot(
        running: false,
        degradeLevel: 0,
        totalErrors: 0,
        stats: [
          for (final p in _metrics) ObdPidStats(pid: p.pid, name: p.name),
        ],
        actualHz: const {},
      );

  Future<ElmInitResult> connect(
    String address, {
    String? protocolHint,
    bool kwpFallback = true,
    void Function(ObdConnectStage stage)? onStage,
    Duration timeout = const Duration(seconds: 8),
  }) async {
    if (_disposed) throw StateError('ObdSession disposed');
    if (_connecting) {
      throw const ObdConnectException(
        code: 'busy',
        message: 'Подключение уже выполняется',
      );
    }
    _connecting = true;
    try {
      await _disconnectInternal(clearLog: false);
      onStage?.call(ObdConnectStage.connecting);
      final connectStarted = clock.nowUtcMs();
      try {
        await transport.connect(address, timeout: timeout);
      } on TransportException catch (e) {
        throw ObdConnectException(
          code: e.code,
          message: _humanTransportError(e.code, e.message),
        );
      } catch (e) {
        throw ObdConnectException(
          code: 'connect_failed',
          message: e.toString(),
        );
      }
      _transportConnected = true;
      onStage?.call(ObdConnectStage.adapterConnected);
      final client = Elm327Client(transport: transport, clock: clock, log: log);
      _client = client;
      onStage?.call(ObdConnectStage.initializing);
      log.add(
        'info',
        'Транспорт подключён (${timeout.inMilliseconds} мс), инициализация',
        tsUtcMs: clock.nowUtcMs(),
      );
      try {
        // ignore: unused_local_variable
        final protocolHintUsed = protocolHint;
        final init = await client.initialize(kwpFallback: kwpFallback);
        _init = init;
        _ecuConnected = true;
        final metrics = <PidDefinition>[];
        for (final p in PidRegistry.metrics) {
          if (p == PidRegistry.adapterVoltage) continue;
          if (init.supportedPids.contains(
            int.parse(p.pid.substring(2), radix: 16),
          )) {
            metrics.add(p);
          } else if (init.bus == ObdBus.kwp &&
              (p == PidRegistry.coolant || p == PidRegistry.voltage)) {
            if (await _probeMetric(client, p)) metrics.add(p);
          }
        }
        if (!metrics.contains(PidRegistry.voltage) &&
            await _probeMetric(client, PidRegistry.adapterVoltage)) {
          metrics.add(PidRegistry.adapterVoltage);
        }
        _metrics = metrics;
        final elapsed = clock.nowUtcMs() - connectStarted;
        log.add(
          'info',
          'ЭБУ на связи за $elapsed мс, метрик: ${_metrics.length}',
          tsUtcMs: clock.nowUtcMs(),
        );
        _stats.add(schedulerSnapshot);
        onStage?.call(ObdConnectStage.ecuConnected);
        return init;
      } on ElmInitException catch (e) {
        _ecuConnected = false;
        log.add(
          'error',
          'Инициализация: ${e.code} ${e.message}',
          tsUtcMs: clock.nowUtcMs(),
        );
        if (e.stage == 'adapter' || !e.adapterConnected) {
          await _closeTransport();
        }
        throw ObdConnectException(
          code: e.code,
          message: e.message.isEmpty ? 'ЭБУ не отвечает' : e.message,
          stage: e.stage,
          adapterConnected: _transportConnected,
        );
      } on ElmException catch (e) {
        _ecuConnected = false;
        log.add(
          'error',
          'Инициализация: ${e.code} ${e.message}',
          tsUtcMs: clock.nowUtcMs(),
        );
        await _closeTransport();
        throw ObdConnectException(
          code: e.code,
          message: e.message,
          adapterConnected: false,
        );
      }
    } finally {
      _connecting = false;
    }
  }

  String _humanTransportError(String code, String detail) {
    return switch (code) {
      'permission_denied' =>
        'Нет разрешения Bluetooth. Разрешите «Устройства рядом» в настройках.',
      'bluetooth_off' => 'Bluetooth выключен.',
      'timeout' => 'Превышено время подключения к адаптеру.',
      'not_bonded' => 'Адаптер не найден в списке сопряжённых устройств.',
      'bluetooth_unavailable' => 'Bluetooth недоступен на устройстве.',
      'io_error' =>
        'Ошибка Bluetooth-соединения. Убедитесь, что Car Scanner отключён.',
      _ => detail.isEmpty ? 'Ошибка подключения ($code)' : detail,
    };
  }

  Future<void> _closeTransport() async {
    _transportConnected = false;
    _ecuConnected = false;
    try {
      await transport.disconnect();
    } catch (_) {}
  }

  Future<void> _disconnectInternal({bool clearLog = false}) async {
    await stopPolling();
    final was = _transportConnected;
    _transportConnected = false;
    _ecuConnected = false;
    _init = null;
    _metrics = const [];
    _client = null;
    if (clearLog) log.clear();
    if (was) {
      try {
        await transport.disconnect();
      } catch (_) {}
      log.add('info', 'Отключено', tsUtcMs: clock.nowUtcMs());
    }
  }

  Future<void> disconnect() => _disconnectInternal(clearLog: false);

  Future<void> clearLog() async => log.clear();

  void startPolling() {
    if (_scheduler?.isRunning == true) return;
    if (!_ecuConnected || _client == null) return;
    if (_metrics.isEmpty) {
      _stats.add(schedulerSnapshot);
      return;
    }
    final scheduler = ObdScheduler(
      pids: _metrics,
      clock: clock,
      execute: _executePid,
      onReading: (r) {
        if (!_readings.isClosed) _readings.add(r);
      },
      onStats: (s) {
        if (!_stats.isClosed) _stats.add(s);
      },
      onError: (e, st) {
        log.add('error', 'Scheduler: $e', tsUtcMs: clock.nowUtcMs());
      },
    );
    _scheduler = scheduler;
    scheduler.start();
    _stats.add(scheduler.snapshot);
  }

  Future<void> stopPolling() async {
    final s = _scheduler;
    if (s != null) {
      await s.stop();
      _scheduler = null;
      if (!_stats.isClosed) _stats.add(s.snapshot);
    }
  }

  Future<bool> _probeMetric(Elm327Client client, PidDefinition def) async {
    final reading = await _executePid(def);
    log.add(
      'info',
      'Проверка ${def.pid}: ${reading.error ?? reading.status.name}',
      tsUtcMs: reading.tsUtcMs,
    );
    if (client.isClosed || client.isDesynced) {
      throw ElmException(
        reading.error ?? 'desync_required',
        'Потеряна связь при проверке ${def.pid}',
      );
    }
    return reading.status == PidStatus.valid;
  }

  Future<PidReading> _executePid(PidDefinition def) async {
    final client = _client;
    if (client == null || !_ecuConnected) {
      return PidReading(
        pid: def.pid,
        name: def.name,
        unit: def.unit,
        status: PidStatus.unavailable,
        tsUtcMs: clock.nowUtcMs(),
        monoUs: clock.nowMonoUs(),
        source: source,
        error: 'not_connected',
      );
    }
    try {
      if (def == PidRegistry.adapterVoltage) {
        final timer = Stopwatch()..start();
        final raw = await client.sendAt(
          def.pid,
          timeout: const Duration(milliseconds: 1400),
        );
        final value = _parseAdapterVoltage(raw);
        return PidReading(
          pid: def.pid,
          name: def.name,
          unit: def.unit,
          value: value,
          status: value == null ? PidStatus.unavailable : PidStatus.valid,
          tsUtcMs: clock.nowUtcMs(),
          monoUs: clock.nowMonoUs(),
          source: 'obd_adapter',
          rawHex: raw,
          rttMs: timer.elapsedMilliseconds,
          error: value == null ? 'invalid_adapter_voltage' : null,
        );
      }
      final ex = await client.sendObd(
        def.pid,
        timeout: const Duration(milliseconds: 1400),
      );
      final ts = ex.endedUtcMs;
      final mono = ex.endedMonoUs;
      if (!ex.parsed.ok) {
        final err = ex.parsed.error ?? 'no_response';
        if (err == 'invalid_hex' || err == 'incomplete_frame') {
          return PidReading(
            pid: def.pid,
            name: def.name,
            unit: def.unit,
            status: PidStatus.invalid,
            tsUtcMs: ts,
            monoUs: mono,
            source: source,
            rawHex: rawHexToDisplay(ex.raw),
            rttMs: ex.rttMs,
            error: err,
          );
        }
        return PidReading(
          pid: def.pid,
          name: def.name,
          unit: def.unit,
          status: PidStatus.unavailable,
          tsUtcMs: ts,
          monoUs: mono,
          source: source,
          rawHex: rawHexToDisplay(ex.raw),
          rttMs: ex.rttMs,
          error: err,
        );
      }
      final values = <double>[];
      String? raw;
      for (final frame in ex.parsed.frames) {
        final v = def.decodeFrame(frame.data);
        if (v != null) {
          values.add(v);
          raw ??= frame.rawHex;
        }
      }
      if (values.isEmpty) {
        return PidReading(
          pid: def.pid,
          name: def.name,
          unit: def.unit,
          status: PidStatus.invalid,
          tsUtcMs: ts,
          monoUs: mono,
          source: source,
          rawHex: rawHexToDisplay(ex.raw),
          rttMs: ex.rttMs,
          error: 'decode_failed',
        );
      }
      // Do not mix different ECUs' answers for one PID.
      final firstValue = values.first;
      if (values.any((v) => (v - firstValue).abs() > 0.0001)) {
        return PidReading(
          pid: def.pid,
          name: def.name,
          unit: def.unit,
          status: PidStatus.invalid,
          tsUtcMs: ts,
          monoUs: mono,
          source: source,
          rawHex: rawHexToDisplay(ex.raw),
          rttMs: ex.rttMs,
          error: 'ambiguous_ecu',
        );
      }
      return PidReading(
        pid: def.pid,
        name: def.name,
        unit: def.unit,
        value: firstValue,
        status: PidStatus.valid,
        tsUtcMs: ts,
        monoUs: mono,
        source: source,
        rawHex: raw,
        rttMs: ex.rttMs,
      );
    } on ElmException catch (e) {
      if (e.code == 'desync_required' ||
          e.code == 'transport_closed' ||
          e.code == 'not_connected' ||
          e.code == 'closed' ||
          e.code == 'eof' ||
          e.code == 'connection_lost' ||
          e.code == 'io_error' ||
          e.code == 'write_failed' ||
          e.code == 'disconnected') {
        _notifyFailure(e.code, e.message);
      }
      return PidReading(
        pid: def.pid,
        name: def.name,
        unit: def.unit,
        status: PidStatus.unavailable,
        tsUtcMs: clock.nowUtcMs(),
        monoUs: clock.nowMonoUs(),
        source: def == PidRegistry.adapterVoltage ? 'obd_adapter' : source,
        error: e.code,
      );
    }
  }

  void _notifyFailure(String code, String message) {
    if (_disposed) return;
    _failures.add(ObdFailureEvent(code, message));
  }

  /// Reads DTCs/monitors once. Polling is paused so only one command is active.
  Future<DiagnosticSnapshot> readDiagnostics() async {
    final client = _client;
    if (client == null || !_ecuConnected) {
      throw const ObdConnectException(
        code: 'not_connected',
        message: 'Нет соединения с ЭБУ',
      );
    }
    await stopPolling();

    MonitorStatus? monitor;
    String? monitorError;
    try {
      final ex = await client.sendObd(
        '0101',
        timeout: const Duration(milliseconds: 1800),
      );
      if (ex.parsed.ok) {
        for (final f in ex.parsed.frames) {
          final parsed = parseMonitorStatus(f.data);
          if (parsed != null) {
            monitor = parsed;
            break;
          }
        }
        if (monitor == null) monitorError = 'decode_failed';
      } else {
        monitorError = ex.parsed.error ?? 'no_response';
      }
    } on ElmException catch (e) {
      monitorError = e.code;
      _handleDiagnosticException(e, client);
    }

    Future<DtcReadResult> readMode(
      String command, {
      Duration timeout = const Duration(milliseconds: 3000),
    }) async {
      try {
        final ex = await client.sendObd(command, timeout: timeout);
        if (!ex.parsed.ok) {
          final nrc = ex.parsed.negativeResponseCode;
          return DtcReadResult(
            codes: const [],
            error: switch (nrc) {
              0x11 => 'service_not_supported',
              int() =>
                'negative_response_${nrc.toRadixString(16).padLeft(2, '0')}',
              null => ex.parsed.error ?? 'no_response',
            },
          );
        }
        final codes = decodeDtcFrames(ex.parsed.frames);
        return DtcReadResult(codes: codes);
      } on ElmException catch (e) {
        _handleDiagnosticException(e, client);
        return DtcReadResult(codes: const [], error: e.code);
      }
    }

    final stored = await readMode('03');
    final pending = await readMode(
      '07',
      timeout: const Duration(milliseconds: 2200),
    );
    final permanent = await readMode(
      '0A',
      timeout: const Duration(milliseconds: 2200),
    );

    String? vin;
    try {
      final ex = await client.sendObd(
        '0902',
        timeout: const Duration(milliseconds: 3500),
      );
      if (ex.parsed.ok) vin = decodeVin(ex.parsed.frames);
    } on ElmException catch (e) {
      _handleDiagnosticException(e, client);
    }

    final freezeFrame = await _tryFreezeFrame(client);
    return DiagnosticSnapshot(
      tsUtcMs: clock.nowUtcMs(),
      monitor: monitor,
      monitorError: monitorError,
      storedResult: stored,
      pendingResult: pending,
      permanentResult: permanent,
      vin: vin,
      protocolNumber: _init?.protocolNumber,
      protocolDescription: _init?.protocolDescription ?? '',
      adapterVersion: _init?.adapterVersion ?? '',
      demo: demo,
      freezeFrame: freezeFrame,
    );
  }

  /// Reads freeze frame 0 for a small whitelisted PID subset (mode 02).
  /// ECUs without a stored frame answer NO DATA; that returns null.
  Future<Map<String, dynamic>?> _tryFreezeFrame(Elm327Client client) async {
    final result = <String, dynamic>{};
    for (final def in PidRegistry.freezeFramePids) {
      final cmd = '02${def.pid.substring(2)}00';
      try {
        final ex = await client.sendObd(
          cmd,
          timeout: const Duration(milliseconds: 1400),
        );
        if (!ex.parsed.ok) {
          // No stored frame: stop on the first empty answer.
          if (result.isEmpty) return null;
          continue;
        }
        for (final f in ex.parsed.frames) {
          if (f.data.length < 2 + def.bytes) continue;
          final pidEcho = int.parse(def.pid.substring(2, 4), radix: 16);
          if (f.data[0] != pidEcho || f.data[1] != 0) continue;
          final value = def.decode?.call(f.data.sublist(2));
          if (value == null || value.isNaN || value.isInfinite) continue;
          final label = PidRegistry.namesRu[def.pid] ?? def.name;
          final text = value == value.roundToDouble()
              ? value.toStringAsFixed(0)
              : value.toStringAsFixed(1);
          result['$label, ${def.unit}'] = text;
          break;
        }
      } on ElmException catch (e) {
        _handleDiagnosticException(e, client);
        if (result.isEmpty) return null;
      }
    }
    return result.isEmpty ? null : result;
  }

  void _handleDiagnosticException(ElmException e, Elm327Client client) {
    if (client.isDesynced ||
        e.code == 'desync_required' ||
        e.code == 'not_connected' ||
        e.code == 'closed' ||
        e.code == 'eof' ||
        e.code == 'connection_lost' ||
        e.code == 'io_error') {
      _notifyFailure(e.code, e.message);
    }
  }

  Future<Map<String, dynamic>> readAdapterInfo() async {
    final client = _client;
    if (client == null) return const {};
    final result = <String, dynamic>{
      'version': _init?.adapterVersion,
      'protocolNumber': _init?.protocolNumber,
      'protocolDescription': _init?.protocolDescription,
      'protocolCodeRaw': _init?.protocolCodeRaw,
      'supportedPids': _init?.supportedPids.toList() ?? const [],
    };
    try {
      result['adapterVersionAti'] = await client.sendAt(
        'ATI',
        timeout: const Duration(milliseconds: 1500),
      );
    } catch (_) {}
    try {
      final rv = await client.sendAt(
        'ATRV',
        timeout: const Duration(milliseconds: 1500),
      );
      result['adapterVoltageRaw'] = rv;
      final voltage = _parseAdapterVoltage(rv);
      if (voltage != null) result['adapterVoltage'] = voltage;
    } catch (_) {}
    return result;
  }

  double? _parseAdapterVoltage(String raw) {
    final match = RegExp(r'^([0-9]+(?:[.,][0-9]+)?)\s*V$')
        .firstMatch(raw.trim());
    final digits = match?.group(1);
    return digits == null ? null : double.tryParse(digits.replaceAll(',', '.'));
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await stopPolling();
    await _closeTransport();
    await _readings.close();
    await _stats.close();
    await _failures.close();
  }
}
