import 'dart:async';
import 'dart:convert';

import 'package:garage_obd_transport/garage_obd_transport.dart';

import '../clock.dart';
import 'pid.dart';
import 'response_parser.dart';

class ObdLogEntry {
  const ObdLogEntry({
    required this.tsUtcMs,
    required this.monoUs,
    required this.direction,
    required this.text,
  });
  final int tsUtcMs;
  final int monoUs;
  final String direction; // tx, rx, info, error
  final String text;
}

class ObdLogBuffer {
  ObdLogBuffer({this.maxEntries = 600});
  final int maxEntries;
  final List<ObdLogEntry> _entries = [];

  List<ObdLogEntry> get snapshot => List.unmodifiable(_entries);

  void add(String direction, String text, {int? tsUtcMs, int? monoUs}) {
    _entries.add(
      ObdLogEntry(
        tsUtcMs: tsUtcMs ?? DateTime.now().toUtc().millisecondsSinceEpoch,
        monoUs: monoUs ?? 0,
        direction: direction,
        text: text,
      ),
    );
    while (_entries.length > maxEntries) {
      _entries.removeAt(0);
    }
  }

  void clear() => _entries.clear();

  /// Text export masks adapter addresses and VIN-like values by default.
  String exportText({
    List<String> sensitive = const [],
    bool maskPersonal = true,
  }) {
    final buffer = StringBuffer();
    for (final e in _entries) {
      var text = e.direction == 'tx'
          ? e.text
          : e.text.replaceAll('\r', '\\r').replaceAll('\n', '\\n');
      for (final value in sensitive) {
        if (value.trim().length < 4) continue;
        text = text.replaceAll(
          RegExp(RegExp.escape(value), caseSensitive: false),
          '[скрыто]',
        );
      }
      if (maskPersonal) {
        text = text.replaceAll(
          RegExp(r'([0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}'),
          '[MAC]',
        );
        // Plain 17-char VIN candidates, never part of a hex dump.
        text = text.replaceAll(RegExp(r'\b[A-HJ-NPR-Z0-9]{17}\b'), '[VIN]');
      }
      final time = DateTime.fromMillisecondsSinceEpoch(
        e.tsUtcMs,
        isUtc: true,
      ).toIso8601String();
      buffer.writeln('$time ${e.direction.toUpperCase()} $text');
    }
    return buffer.toString();
  }
}

class ElmException implements Exception {
  const ElmException(this.code, [this.message = '']);
  final String code;
  final String message;
  @override
  String toString() =>
      'ElmException($code${message.isEmpty ? '' : ': $message'})';
}

class ElmInitException extends ElmException {
  const ElmInitException(
    super.code, [
    super.message,
    this.stage = 'adapter',
    this.adapterConnected = true,
  ]);
  final String stage; // adapter, ecu
  final bool adapterConnected;
}

class ElmRawResponse {
  const ElmRawResponse({
    required this.command,
    required this.raw,
    required this.rttMs,
    required this.startedUtcMs,
    required this.endedUtcMs,
    required this.startedMonoUs,
    required this.endedMonoUs,
  });
  final String command;
  final String raw;
  final int rttMs;
  final int startedUtcMs;
  final int endedUtcMs;
  final int startedMonoUs;
  final int endedMonoUs;
}

class ElmExchange {
  const ElmExchange({
    required this.command,
    required this.raw,
    required this.parsed,
    required this.rttMs,
    required this.startedUtcMs,
    required this.endedUtcMs,
    required this.startedMonoUs,
    required this.endedMonoUs,
  });
  final String command;
  final String raw;
  final ParsedObdResponse parsed;
  final int rttMs;
  final int startedUtcMs;
  final int endedUtcMs;
  final int startedMonoUs;
  final int endedMonoUs;
}

class ElmInitResult {
  const ElmInitResult({
    required this.adapterVersion,
    required this.protocolDescription,
    required this.protocolCodeRaw,
    required this.protocolNumber,
    required this.bus,
    required this.supportedPids,
    required this.kwpFallbackUsed,
    required this.durationMs,
  });
  final String adapterVersion;
  final String protocolDescription;
  final String protocolCodeRaw;
  final int? protocolNumber;
  final ObdBus bus;
  final Set<int> supportedPids;
  final bool kwpFallbackUsed;
  final int durationMs;
}

/// Strict read-only whitelist. No arbitrary commands from UI or logs.
class ElmWhitelist {
  static const at = <String>{
    'ATZ',
    'ATE0',
    'ATL0',
    'ATS0',
    'ATH0',
    'ATH1',
    'ATSP0',
    'ATSP5',
    'ATDP',
    'ATDPN',
    'ATRV',
    'ATI',
  };

  static const obd = <String>{
    // Supported PID probes
    '0100', '0120', '0140', '0160',
    // Live metrics
    '0104', '0105', '0106', '0107', '0108', '0109', '010B', '010C', '010D',
    '010E', '010F', '0110', '0111', '0114', '0115', '0118', '0119', '011C',
    '0121', '012F', '0131', '0133', '0142', '0146', '015C', '015E',
    // Monitors, VIN and standard DTC modes
    '0101', '0103', '0902', '03', '07', '0A',
    // Freeze frame 0 for the PidRegistry.freezeFramePids subset
    '020400', '020500', '020C00', '020D00', '020E00', '021000', '021100',
    '024200', '024600', '025C00',
  };

  static bool allowsAt(String cmd) => at.contains(cmd.toUpperCase());
  static bool allowsObd(String cmd) => obd.contains(cmd.toUpperCase());
}

class Elm327Client {
  Elm327Client({
    required this.transport,
    required this.clock,
    ObdLogBuffer? log,
    this.logEnabled = true,
  }) : log = log ?? ObdLogBuffer();

  final ObdTransport transport;
  final AppClock clock;
  final ObdLogBuffer log;
  bool logEnabled;

  ObdBus bus = ObdBus.unknown;
  bool headers = false;

  Future<void> _tail = Future.value();
  String _leftover = '';
  bool _desynced = false;
  bool _closed = false;

  bool get isDesynced => _desynced;
  bool get isClosed => _closed;

  Future<T> _serialize<T>(Future<T> Function() action) {
    final previous = _tail;
    final gate = Completer<void>();
    _tail = gate.future;
    return previous.then((_) async {
      try {
        return await action();
      } finally {
        gate.complete();
      }
    });
  }

  void _log(String direction, String text) {
    if (!logEnabled) return;
    log.add(
      direction,
      text,
      tsUtcMs: clock.nowUtcMs(),
      monoUs: clock.nowMonoUs(),
    );
  }

  Future<ElmRawResponse> _exchangeRawUnlocked(
    String command,
    Duration timeout,
  ) async {
    if (_closed) throw const ElmException('transport_closed');
    if (_desynced) {
      final synced = await _resync();
      if (!synced) {
        throw const ElmException(
          'desync_required',
          'Нет синхронизации по prompt >',
        );
      }
    }
    // Whitespace after a prompt is safe to drop; anything else is stale traffic.
    _leftover = _leftover.trim();
    if (_leftover.contains('>')) {
      _leftover = _leftover.substring(_leftover.lastIndexOf('>') + 1).trim();
    }
    if (_leftover.isNotEmpty) _desynced = true;
    if (_desynced) {
      final synced = await _resync();
      if (!synced) {
        throw const ElmException(
          'desync_required',
          'Нет синхронизации по prompt >',
        );
      }
    }
    final startedUtc = clock.nowUtcMs();
    final startedMono = clock.nowMonoUs();
    final sw = Stopwatch()..start();
    _log('tx', command);
    try {
      await transport.write(
        '$command\r'.codeUnits,
        timeout: const Duration(seconds: 2),
      );
    } on TransportException catch (e) {
      _log('error', 'write ${e.code}');
      if (e.code == 'not_connected' ||
          e.code == 'io_error' ||
          e.code == 'disconnected' ||
          e.code == 'remote_closed') {
        _closed = true;
      }
      throw ElmException(e.code, e.message);
    }
    final deadline = DateTime.now().add(timeout);
    final buffer = StringBuffer();
    while (true) {
      final remaining = deadline.difference(DateTime.now());
      if (remaining <= Duration.zero) {
        sw.stop();
        _log('error', '$command timeout ${timeout.inMilliseconds}ms');
        _desynced = true;
        final synced = await _resync();
        if (_closed) throw const ElmException('closed', 'Соединение потеряно');
        throw ElmException(
          'timeout',
          synced
              ? 'Таймаут ответа, буфер очищен'
              : 'Таймаут и потеря синхронизации',
        );
      }
      final poll = remaining < const Duration(milliseconds: 120)
          ? remaining
          : const Duration(milliseconds: 120);
      TransportChunk chunk;
      try {
        chunk = await transport.read(timeout: poll);
      } on TransportException catch (e) {
        sw.stop();
        _closed = true;
        throw ElmException(e.code, e.message);
      }
      if (chunk.closed) {
        sw.stop();
        _closed = true;
        _log('error', 'closed ${chunk.errorCode ?? ''}');
        throw ElmException(chunk.errorCode ?? 'closed', 'Соединение закрыто');
      }
      if (chunk.bytes.isEmpty) continue;
      final text = String.fromCharCodes(chunk.bytes);
      _log('rx', text);
      buffer.write(text);
      final full = buffer.toString();
      final prompt = full.indexOf('>');
      if (prompt >= 0) {
        sw.stop();
        final raw = full.substring(0, prompt);
        _leftover = full.substring(prompt + 1);
        if (_leftover.trim().isNotEmpty) _desynced = true;
        return ElmRawResponse(
          command: command,
          raw: raw,
          rttMs: sw.elapsedMilliseconds,
          startedUtcMs: startedUtc,
          endedUtcMs: clock.nowUtcMs(),
          startedMonoUs: startedMono,
          endedMonoUs: clock.nowMonoUs(),
        );
      }
    }
  }

  Future<bool> _resync({
    Duration window = const Duration(milliseconds: 450),
  }) async {
    final deadline = DateTime.now().add(window);
    final buffer = StringBuffer(_leftover);
    while (true) {
      final full = buffer.toString();
      final prompt = full.indexOf('>');
      if (prompt >= 0) {
        final after = full.substring(full.lastIndexOf('>') + 1);
        _leftover = after;
        _desynced = after.trim().isNotEmpty;
        return !_desynced;
      }
      final remaining = deadline.difference(DateTime.now());
      if (remaining <= Duration.zero) {
        _leftover = '';
        _desynced = true;
        return false;
      }
      TransportChunk chunk;
      try {
        chunk = await transport.read(
          timeout: remaining < const Duration(milliseconds: 100)
              ? remaining
              : const Duration(milliseconds: 100),
        );
      } on TransportException catch (e) {
        _log('error', 'resync ${e.code}');
        _closed = true;
        _desynced = true;
        return false;
      }
      if (chunk.closed) {
        _closed = true;
        _desynced = true;
        return false;
      }
      if (chunk.bytes.isEmpty) continue;
      final text = String.fromCharCodes(chunk.bytes);
      _log('rx(resync)', text);
      buffer.write(text);
    }
  }

  Future<void> resetSync() async {
    await _serialize(() async {
      _leftover = '';
      _desynced = false;
      _closed = false;
      final ok = await _resync(window: const Duration(milliseconds: 120));
      _desynced = !ok;
    });
  }

  Future<String> sendAt(
    String command, {
    Duration timeout = const Duration(seconds: 2),
  }) {
    final cmd = command.toUpperCase();
    if (!ElmWhitelist.allowsAt(cmd)) {
      throw ArgumentError.value(
        command,
        'command',
        'AT command is not in the read-only whitelist',
      );
    }
    return _serialize(() async {
      final raw = await _exchangeRawUnlocked(cmd, timeout);
      return _cleanAdapterText(raw.raw, cmd);
    });
  }

  Future<ElmExchange> sendObd(
    String command, {
    Duration timeout = const Duration(seconds: 2),
  }) {
    final cmd = command.toUpperCase();
    if (!ElmWhitelist.allowsObd(cmd)) {
      throw ArgumentError.value(
        command,
        'command',
        'OBD command is not in the read-only whitelist',
      );
    }
    return _serialize(() async {
      final raw = await _exchangeRawUnlocked(cmd, timeout);
      final parsed = ObdResponseParser.parse(
        raw.raw,
        cmd,
        bus: bus,
        headers: headers,
      );
      return ElmExchange(
        command: cmd,
        raw: raw.raw,
        parsed: parsed,
        rttMs: raw.rttMs,
        startedUtcMs: raw.startedUtcMs,
        endedUtcMs: raw.endedUtcMs,
        startedMonoUs: raw.startedMonoUs,
        endedMonoUs: raw.endedMonoUs,
      );
    });
  }

  String _cleanAdapterText(String raw, String command) {
    final lines = raw
        .toUpperCase()
        .replaceAll('\r', '\n')
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    final out = <String>[];
    for (final line in lines) {
      if (line.replaceAll(' ', '') == command) continue;
      out.add(line);
    }
    final text = out.join('\n');
    if (text.contains('UNABLE TO CONNECT')) {
      throw const ElmException('unable_to_connect');
    }
    if (text.contains('BUS ERROR') || text.contains('CAN ERROR')) {
      throw const ElmException('bus_error');
    }
    if (text.contains('...') || text.contains('STOPPED')) {
      throw const ElmException('stopped');
    }
    if (text.split('\n').any((l) => l.contains('?') || l.contains('ERROR'))) {
      throw const ElmException('adapter_error', 'Адаптер не понял команду');
    }
    return text;
  }

  Future<ElmInitResult> initialize({bool kwpFallback = true}) {
    return _serialize(() async {
      final sw = Stopwatch()..start();
      _leftover = '';
      _desynced = false;
      _closed = false;
      log.add(
        'info',
        'Начало инициализации ELM327',
        tsUtcMs: clock.nowUtcMs(),
        monoUs: clock.nowMonoUs(),
      );

      Future<String> at(
        String cmd, {
        Duration timeout = const Duration(seconds: 2),
      }) async {
        final raw = await _exchangeRawUnlocked(cmd, timeout);
        final text = _cleanAdapterText(raw.raw, cmd);
        if (text.isEmpty) throw ElmInitException('adapter_empty_response', cmd);
        return text;
      }

      String version;
      try {
        version = await at('ATZ', timeout: const Duration(milliseconds: 2500));
      } on ElmException catch (e) {
        throw ElmInitException(
          e.code,
          'Адаптер не ответил на ATZ: ${e.message}',
        );
      }
      final versionClean = version.split('\n').first.trim();
      for (final cmd in const ['ATE0', 'ATL0', 'ATS0', 'ATH0']) {
        try {
          await at(cmd);
        } on ElmException catch (e) {
          throw ElmInitException(e.code, 'Ошибка настройки $cmd: ${e.message}');
        }
      }
      try {
        await at('ATSP0');
      } on ElmException catch (e) {
        throw ElmInitException(e.code, 'Ошибка ATSP0: ${e.message}');
      }
      headers = false;

      Future<ElmExchange> probe(
        String cmd, {
        Duration timeout = const Duration(milliseconds: 3500),
      }) => _exchangeRawUnlocked(cmd, timeout).then((raw) {
        final parsed = ObdResponseParser.parse(
          raw.raw,
          cmd,
          bus: bus,
          headers: headers,
        );
        return ElmExchange(
          command: cmd,
          raw: raw.raw,
          parsed: parsed,
          rttMs: raw.rttMs,
          startedUtcMs: raw.startedUtcMs,
          endedUtcMs: raw.endedUtcMs,
          startedMonoUs: raw.startedMonoUs,
          endedMonoUs: raw.endedMonoUs,
        );
      });

      var first = await probe('0100');
      var usedKwpFallback = false;
      if (!first.parsed.ok) {
        if (!kwpFallback) {
          throw ElmInitException(
            first.parsed.error ?? 'ecu_no_response',
            'ЭБУ не ответил после автоопределения',
            'ecu',
          );
        }
        // Bounded BMW-profile fallback: ISO 14230-4 KWP2000 Fast Init (ELM protocol 5).
        try {
          await at('ATSP5');
        } on ElmException catch (e) {
          throw ElmInitException(
            e.code,
            'Fallback ATSP5 не принят: ${e.message}',
            'ecu',
          );
        }
        first = await probe(
          '0100',
          timeout: const Duration(milliseconds: 3000),
        );
        if (!first.parsed.ok) {
          throw ElmInitException(
            first.parsed.error ?? 'ecu_no_response',
            'ЭБУ не отвечает ни в авторежиме, ни в KWP2000 Fast',
            'ecu',
          );
        }
        usedKwpFallback = true;
      }
      if (first.parsed.frames.first.data.length < 5 ||
          first.parsed.frames.first.data[0] != 0x00) {
        throw const ElmInitException(
          'bad_0100_response',
          'Некорректный ответ на 0100',
          'ecu',
        );
      }

      String protocolDescription = '';
      String protocolCodeRaw = '';
      int? protocolNumber;
      try {
        protocolDescription = (await at(
          'ATDP',
          timeout: const Duration(milliseconds: 1500),
        )).replaceAll('\n', ' ').trim();
      } on ElmException catch (_) {
        protocolDescription = usedKwpFallback ? 'ISO 14230-4 (KWP FAST)' : '';
      }
      try {
        protocolCodeRaw = await at(
          'ATDPN',
          timeout: const Duration(milliseconds: 1500),
        );
        protocolNumber = parseProtocolNumber(protocolCodeRaw);
      } on ElmException catch (_) {
        protocolNumber = usedKwpFallback ? 5 : null;
      }
      if (usedKwpFallback && (protocolNumber == null || protocolNumber == 0)) {
        protocolNumber = 5;
      }
      bus = busFromProtocol(
        protocolNumber,
        hint: '$protocolDescription ${protocolCodeRaw.toUpperCase()}',
      );

      final supported = <int>{};
      Future<void> collectRanges(Set<int> fromFirst) async {
        supported.addAll(fromFirst);
        var base = 0x00;
        var bits = fromFirst;
        while (true) {
          final nextProbe = base + 0x20;
          if (nextProbe > 0x60 || !bits.contains(nextProbe)) break;
          final cmd =
              '01${nextProbe.toRadixString(16).padLeft(2, '0').toUpperCase()}';
          if (!ElmWhitelist.allowsObd(cmd)) break;
          final exchange = await probe(
            cmd,
            timeout: const Duration(milliseconds: 1200),
          );
          if (!exchange.parsed.ok) break;
          final frames = exchange.parsed.frames;
          if (frames.isEmpty) break;
          final nextBits = parseSupportedPids(frames.first.data, nextProbe);
          supported.addAll(nextBits);
          bits = nextBits;
          base = nextProbe;
        }
      }

      await collectRanges(
        parseSupportedPids(first.parsed.frames.first.data, 0x00),
      );
      sw.stop();
      log.add(
        'info',
        'Инициализация завершена: $versionClean; протокол=$protocolNumber ($bus); PID=${supported.length}; fallbackKWP=$usedKwpFallback',
        tsUtcMs: clock.nowUtcMs(),
        monoUs: clock.nowMonoUs(),
      );
      return ElmInitResult(
        adapterVersion: versionClean,
        protocolDescription: protocolDescription,
        protocolCodeRaw: protocolCodeRaw,
        protocolNumber: protocolNumber,
        bus: bus,
        supportedPids: supported,
        kwpFallbackUsed: usedKwpFallback,
        durationMs: sw.elapsedMilliseconds,
      );
    });
  }
}

int? parseProtocolNumber(String raw) {
  var s = raw.toUpperCase().replaceAll(RegExp(r'[^0-9A-F]'), '');
  if (s.isEmpty) return null;
  // ELM327 prefixes the automatically detected protocol with "A": A5, A6, A7.
  if (s.length >= 2 && s[0] == 'A') s = s.substring(1);
  if (s.isEmpty) return null;
  final first = s.substring(0, 1);
  return int.tryParse(first, radix: 16);
}

ObdBus busFromProtocol(int? protocolNumber, {String hint = ''}) {
  switch (protocolNumber) {
    case 3:
    case 6:
    case 8:
    case 11:
      return ObdBus.can11;
    case 7:
    case 9:
    case 12:
      return ObdBus.can29;
    case 4:
    case 5:
      return ObdBus.kwp;
  }
  final h = hint.toUpperCase();
  if (h.contains('KWP') || h.contains('ISO 14230')) return ObdBus.kwp;
  if (h.contains('29')) return ObdBus.can29;
  if (h.contains('CAN') || h.contains('15765')) return ObdBus.can11;
  return ObdBus.unknown;
}

/// Handles first-frame multi-line DTC payloads by parsing each service response.
List<DtcCode> decodeDtcExchange(ElmExchange exchange) =>
    decodeDtcFrames(exchange.parsed.frames);

String? decodeVin(List<ObdFrame> frames) {
  final bytes = <int>[];
  for (final f in frames) {
    if (f.service != 0x49) continue;
    if (f.data.isEmpty) continue;
    // 49 02 01 <ascii...>; the second byte is the frame/sequence number.
    if (f.data[0] == 0x02) {
      bytes.addAll(f.data.length > 1 ? f.data.sublist(2) : <int>[]);
    }
  }
  if (bytes.isEmpty) return null;
  final text = bytes
      .where((b) => b >= 0x20 && b <= 0x7E)
      .map((b) => String.fromCharCode(b))
      .join()
      .replaceAll(RegExp(r'[^A-HJ-NPR-Z0-9]'), '');
  if (text.length < 17) return null;
  return text.substring(0, 17);
}

String rawHexToDisplay(String raw) => raw
    .replaceAll('\r', '\n')
    .split('\n')
    .map((l) => l.trim())
    .where((l) => l.isNotEmpty)
    .join(' | ');

String encodeLogUtf8(ObdLogBuffer log) => log.exportText();

List<int> utf8Bytes(String s) => utf8.encode(s);
