enum ObdBus { unknown, kwp, can11, can29 }

class ObdFrame {
  const ObdFrame({
    required this.service,
    required this.data,
    required this.rawHex,
  });
  final int service;

  /// Bytes after the response service byte (for mode 01 includes PID echo).
  final List<int> data;
  final String rawHex;
}

class ParsedObdResponse {
  const ParsedObdResponse({
    this.frames = const [],
    this.error,
    this.noData = false,
    this.message,
    this.negativeResponseCode,
  });
  final List<ObdFrame> frames;
  final String? error;
  final bool noData;
  final String? message;
  final int? negativeResponseCode;

  bool get ok => error == null && frames.isNotEmpty;
  ObdFrame? get first => frames.isEmpty ? null : frames.first;
}

class _CanAccumulator {
  _CanAccumulator(this.total, this.bytes);
  final int total;
  final List<int> bytes;
}

/// Parses ELM327 text responses: fragmentation, status lines, echo, line indexes,
/// KWP2000/ISO 9141 headers and checksums, CAN 11/29-bit headers + ISO-TP PCI.
class ObdResponseParser {
  static ParsedObdResponse parse(
    String raw,
    String command, {
    ObdBus bus = ObdBus.unknown,
    bool headers = false,
  }) {
    final expected = _expectedService(command);
    final lines = raw
        .toUpperCase()
        .replaceAll('\r', '\n')
        .split('\n')
        .map((l) => l.replaceAll('\t', ' ').trim())
        .where((l) => l.isNotEmpty)
        .toList();
    final frames = <ObdFrame>[];
    final errors = <String>[];
    var noData = false;
    var echoMatched = false;
    int? negativeResponseCode;
    final canAccum = <String, _CanAccumulator>{};

    void emitPayload(String payloadHex, String rawLine, {String? ecu}) {
      if (payloadHex.isEmpty || payloadHex.length.isOdd) {
        errors.add('invalid_hex');
        return;
      }
      final payload = _hexToBytes(payloadHex);
      if (payload.isEmpty) return;
      if (payload[0] == 0x7F) {
        if (payload.length >= 3 && payload[1] + 0x40 == expected) {
          negativeResponseCode ??= payload[2];
          // On KWP a functional Mode 01 request can get an answer and a refusal.
          if (bus == ObdBus.kwp && expected == 0x41) return;
        }
        errors.add('negative_response');
        return;
      }
      if (payload[0] == expected) {
        frames.add(
          ObdFrame(
            service: payload[0],
            data: payload.sublist(1),
            rawHex: payloadHex,
          ),
        );
        return;
      }
      // Header present despite the caller not asking for it: KWP / ISO 9141 has
      // a 3-byte header and one checksum byte, with service at byte 3.
      if (payload.length >= 5 && payload[3] == expected) {
        final data = payload.sublist(4, payload.length - 1);
        frames.add(ObdFrame(service: expected, data: data, rawHex: payloadHex));
        return;
      }
      errors.add('invalid_hex');
    }

    for (final rawLine in lines) {
      final upper = rawLine.toUpperCase();
      final compact = upper.replaceAll(' ', '');
      if (!echoMatched && compact == command.toUpperCase()) {
        echoMatched = true;
        continue;
      }
      if (upper.startsWith('SEARCHING')) continue;
      if (upper.startsWith('BUS INIT')) {
        if (!upper.contains('OK')) errors.add('bus_init');
        continue;
      }
      if (upper.contains('NO DATA')) {
        noData = true;
        continue;
      }
      if (upper.contains('UNABLE TO CONNECT')) {
        errors.add('unable_to_connect');
        continue;
      }
      if (upper.contains('BUS ERROR') || upper.contains('CAN ERROR')) {
        errors.add('bus_error');
        continue;
      }
      if (upper.contains('STOPPED')) {
        errors.add('stopped');
        continue;
      }
      if (upper.contains('BUFFER FULL')) {
        errors.add('buffer_full');
        continue;
      }
      if (upper.contains('DATA ERROR') ||
          upper.contains('RX ERROR') ||
          upper.contains('FB ERROR') ||
          upper.contains('LV RESET') ||
          upper == '?' ||
          upper == 'ERROR') {
        errors.add('adapter_error');
        continue;
      }

      var line = compact;
      // ELM multi-line index prefixes, e.g. `0: 490201...`.
      line = line.replaceFirst(RegExp(r'^\d+:'), '');
      if (line.isEmpty) continue;

      // CAN 11-bit headers, e.g. 7E8 04 41 0C 0B B8.
      final can11 = RegExp(r'^7E[89A-F]').firstMatch(line);
      final can29 = RegExp(r'^18[0-9A-F]{6}').firstMatch(line);
      if (can11 != null || can29 != null) {
        final headerLen = can11 != null ? 3 : 8;
        final id = line.substring(0, headerLen);
        final body = line.substring(headerLen);
        if (body.length < 4 || body.length.isOdd) {
          errors.add('invalid_hex');
          continue;
        }
        final pci = int.parse(body.substring(0, 2), radix: 16);
        final type = pci >> 4;
        if (type == 0) {
          final len = pci & 0x0F;
          // body = PCI byte + data bytes (ELM keeps the 1-byte ISO-TP PCI).
          if (len == 0 || body.length < 2 + len * 2) {
            errors.add('invalid_hex');
            continue;
          }
          emitPayload(body.substring(2, 2 + len * 2), rawLine, ecu: id);
        } else if (type == 1) {
          if (body.length < 4) {
            errors.add('invalid_hex');
            continue;
          }
          final lenLow = int.parse(body.substring(2, 4), radix: 16);
          final total = ((pci & 0x0F) << 8) | lenLow;
          final initial = _hexToBytes(body.substring(4));
          if (initial.isEmpty) {
            errors.add('invalid_hex');
            continue;
          }
          canAccum[id] = _CanAccumulator(total, initial);
          if (initial.length >= total) {
            emitPayload(
              _bytesToHex(initial.sublist(0, total)),
              rawLine,
              ecu: id,
            );
            canAccum.remove(id);
          }
        } else if (type == 2) {
          final acc = canAccum[id];
          if (acc == null) {
            errors.add('invalid_hex');
            continue;
          }
          acc.bytes.addAll(_hexToBytes(body.substring(2)));
          if (acc.bytes.length >= acc.total) {
            emitPayload(
              _bytesToHex(acc.bytes.sublist(0, acc.total)),
              rawLine,
              ecu: id,
            );
            canAccum.remove(id);
          }
        } else if (type == 3) {
          // Flow control frame; ELM handles it, nothing to decode.
        } else {
          errors.add('invalid_hex');
        }
        continue;
      }

      if (line.length.isOdd || !RegExp(r'^[0-9A-F]+$').hasMatch(line)) {
        errors.add('invalid_hex');
        continue;
      }

      // KWP2000 / ISO 9141 with 3-byte header and trailing checksum.
      if (line.length >= 12) {
        final firstByte = int.parse(line.substring(0, 2), radix: 16);
        final maybeHeader =
            (firstByte & 0x80) != 0 || (firstByte >= 0x40 && firstByte <= 0x4F);
        final serviceAt3 = int.parse(line.substring(6, 8), radix: 16);
        if (maybeHeader && serviceAt3 == expected) {
          final payload = line.substring(6, line.length - 2);
          emitPayload(payload, rawLine);
          continue;
        }
      }
      emitPayload(line, rawLine);
    }

    // A pending CAN first frame without all consecutive frames is incomplete.
    if (canAccum.isNotEmpty) errors.add('incomplete_frame');

    if (errors.isNotEmpty) {
      return ParsedObdResponse(
        error: errors.first,
        noData: noData,
        message: errors.join(', '),
        negativeResponseCode: negativeResponseCode,
      );
    }
    if (frames.isEmpty) {
      return ParsedObdResponse(
        error: negativeResponseCode != null
            ? 'negative_response'
            : (noData ? 'no_data' : 'no_response'),
        noData: noData,
        negativeResponseCode: negativeResponseCode,
      );
    }
    return ParsedObdResponse(frames: frames, noData: noData);
  }

  static int _expectedService(String command) {
    final mode = int.parse(command.substring(0, 2), radix: 16);
    return mode + 0x40;
  }

  static List<int> _hexToBytes(String hex) => [
    for (var i = 0; i < hex.length; i += 2)
      int.parse(hex.substring(i, i + 2), radix: 16),
  ];

  static String _bytesToHex(List<int> bytes) => bytes
      .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
      .join();
}

String hexWithSpaces(List<int> bytes) => bytes
    .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
    .join(' ');

class DtcCode {
  const DtcCode(this.raw, this.code, this.descriptionKey);
  final String raw;
  final String code;
  final String descriptionKey;
}

DtcCode decodeDtc(int a, int b) {
  final system = switch (a >> 6) {
    0 => 'P',
    1 => 'C',
    2 => 'B',
    _ => 'U',
  };
  final digit = (a >> 4) & 0x03;
  final rest = ((a & 0x0F) << 8) | b;
  final code =
      '$system$digit${rest.toRadixString(16).padLeft(3, '0').toUpperCase()}';
  return DtcCode(code, code, 'dtc_$code');
}

/// Decodes mode 03/07/0A frames. ELM usually returns one message with a count
/// byte; multi-frame KWP responses are stitched from all frames.
List<DtcCode> decodeDtcFrames(List<ObdFrame> frames) {
  final bytes = <int>[];
  for (final f in frames) {
    if (f.service != 0x43 && f.service != 0x47 && f.service != 0x4A) continue;
    bytes.addAll(f.data);
  }
  if (bytes.isEmpty) return const [];
  var start = 0;
  final count = bytes[0];
  if (count == 0) return const [];
  if (count * 2 <= bytes.length - 1) start = 1;
  final result = <DtcCode>[];
  for (var i = start; i + 1 < bytes.length; i += 2) {
    final a = bytes[i];
    final b = bytes[i + 1];
    if (a == 0 && b == 0) continue;
    // Some KWP ECUs append a repeated count byte on subsequent frames.
    if (i == start &&
        bytes.length > 3 &&
        a == count &&
        b == 0 &&
        i + 3 < bytes.length) {
      i += 1;
      continue;
    }
    final dtc = decodeDtc(a, b);
    if (!result.any((d) => d.code == dtc.code)) result.add(dtc);
  }
  return result;
}
