import 'dart:math' as math;

import 'package:garage_obd_transport/garage_obd_transport.dart';

import '../clock.dart';
import 'pid.dart';

/// Deterministic synthetic ELM327 + KWP2000 ECU used only when demo mode is
/// switched on explicitly. It is a protocol-level mock, not recorded car data.
class DemoObdResponder {
  DemoObdResponder({AppClock? clock}) : _clock = clock ?? AppClock() {
    _startUs = _clock.nowMonoUs();
  }

  final AppClock _clock;
  late final int _startUs;

  static const demoSupportedPids = <int>{
    0x01,
    0x03,
    0x04,
    0x05,
    0x06,
    0x07,
    0x08,
    0x09,
    0x0B,
    0x0C,
    0x0D,
    0x0E,
    0x0F,
    0x10,
    0x11,
    0x1C,
    0x20,
    0x2F,
    0x40,
    0x42,
    0x46,
    0x5C,
    0x5E,
  };
  static const _vin = 'WBA00000000000001'; // synthetic demo VIN

  double _t() => (_clock.nowMonoUs() - _startUs) / 1000000.0;

  double _speedKmh(double t) {
    final p = t % 80.0;
    if (p < 5) return 0;
    if (p < 20) return 55 * ((p - 5) / 15);
    if (p < 38) return 55 + 5 * math.sin((p - 20) / 3);
    if (p < 48) return 72;
    if (p < 57) {
      final k = 72 * (1 - (p - 48) / 9);
      return k < 0 ? 0 : k;
    }
    if (p < 66) return 0;
    if (p < 73) return 35 * ((p - 66) / 7);
    return 35 + 20 * math.sin((p - 73) * 0.2);
  }

  Map<String, double> _values() {
    final t = _t();
    final speed = _speedKmh(t);
    final moving = speed > 0.5;
    final rpm = moving
        ? 1250 + speed * 27 + 90 * math.sin(t * 0.7)
        : 760 + 28 * math.sin(t * 2.0);
    final load = (17 + speed * 0.45 + 9 * math.sin(t * 0.4)).clamp(8.0, 92.0);
    final throttle = (10 + speed * 0.32 + 6 * math.sin(t * 0.3)).clamp(
      8.0,
      85.0,
    );
    final maf = 1.8 + rpm * load / 100.0 * 0.0019;
    final coolant = (89 + 3.5 * math.sin(t / 18)).clamp(75.0, 103.0);
    final voltage = 14.32 + 0.12 * math.sin(t * 0.11);
    final timing = 12 + rpm / 180 + 3 * math.sin(t * 0.5);
    final stft = 3.2 * math.sin(t * 0.3);
    final ltft = -1.5 + 1.7 * math.sin(t * 0.05);
    return {
      '0104': load,
      '0105': coolant,
      '0106': stft,
      '0107': ltft,
      '0108': -stft * 0.6,
      '0109': ltft + 0.8,
      '010B': 32 + load * 0.55,
      '010C': rpm,
      '010D': speed,
      '010E': timing,
      '010F': 24 + 3 * math.sin(t * 0.06),
      '0110': maf,
      '0111': throttle,
      '011C': 1, // OBD standard: EOBD
      '012F': 62 + 8 * math.sin(t * 0.01),
      '0142': voltage,
      '0146': 18 + 2 * math.sin(t * 0.03),
      '015C': 92 + 4 * math.sin(t * 0.04),
      '015E': 0.8 + maf * 0.27,
    };
  }

  static String _hex2(int v) =>
      (v & 0xFF).toRadixString(16).padLeft(2, '0').toUpperCase();
  static String _hex16(int v) => '${_hex2(v >> 8)}${_hex2(v)}';

  String? _mode01(String cmd, Map<String, double> v) {
    final pid = cmd.substring(2);
    // Supported PID probes.
    for (final base in const [0x00, 0x20, 0x40]) {
      final probe = '01${_hex2(base)}';
      if (cmd == probe) {
        final mask = buildSupportedPidMask(demoSupportedPids, base);
        return '41${_hex2(base)}${mask.map(_hex2).join()}';
      }
    }
    if (cmd == '0160') return null;
    if (cmd == '0101') {
      return '410100076504'; // MIL off, no stored DTCs, monitors ready-ish
    }
    if (cmd == '0103') return '4300';
    if (cmd == '0114') {
      return '411480'; // oxygen sensor voltage ~0.5 V (not in metric registry)
    }
    if (cmd == '0115') return '411580';
    if (cmd == '0118') return '411880';
    if (cmd == '0119') return '411980';
    if (cmd == '0121') return '41210000';
    if (cmd == '0131') return '41310096';
    if (cmd == '0133') return '413380';
    final value = v[cmd];
    if (value == null) return null;
    final raw = switch (cmd) {
      '010C' => _hex16((value * 4).round().clamp(0, 0xFFFF)),
      '010D' => _hex2(value.round().clamp(0, 255)),
      '0105' ||
      '010F' ||
      '0146' ||
      '015C' => _hex2((value + 40).round().clamp(0, 255)),
      '0142' => _hex16((value * 1000).round().clamp(0, 0xFFFF)),
      '0104' ||
      '0111' ||
      '012F' ||
      '0133' => _hex2((value * 255 / 100).round().clamp(0, 255)),
      '0110' => _hex16((value * 100).round().clamp(0, 0xFFFF)),
      '010E' => _hex2(((value + 64) * 2).round().clamp(0, 255)),
      '0106' ||
      '0107' ||
      '0108' ||
      '0109' => _hex2((value * 128 / 100 + 128).round().clamp(0, 255)),
      '010B' => _hex2(value.round().clamp(0, 255)),
      '015E' => _hex16((value * 20).round().clamp(0, 0xFFFF)),
      '011C' => _hex2(value.round()),
      _ => null,
    };
    if (raw == null) return null;
    return '41$pid$raw';
  }

  MockReply _ok([String text = 'OK', int delayMs = 6]) =>
      MockReply('$text\r\r>', delay: Duration(milliseconds: delayMs));

  List<MockReply> respond(String rawCommand) {
    final cmd = rawCommand.trim().toUpperCase();
    final values = _values();
    switch (cmd) {
      case 'ATZ':
        return [_ok('ELM327 v2.1 (DEMO)', 120)];
      case 'ATE0':
      case 'ATL0':
      case 'ATS0':
      case 'ATH0':
      case 'ATH1':
      case 'ATSP0':
      case 'ATSP5':
        return [_ok()];
      case 'ATDP':
        return [_ok('ISO 14230-4 (KWP FAST)', 10)];
      case 'ATDPN':
        return [_ok('A5', 8)];
      case 'ATRV':
        return [_ok('14.4V', 10)];
      case 'ATI':
        return [_ok('ELM327 v2.1 (DEMO)', 10)];
      case '03':
        return [_ok('43 00', 12)];
      case '07':
        return [_ok('47 00', 12)];
      case '0A':
        return [_ok('4A 00', 12)];
      case '0902':
        final bytes = _vin.codeUnits;
        final lines = <String>[];
        // 49 02 <frame> then up to 4 data bytes per line, ELM style.
        for (var i = 0; i < bytes.length; i += 4) {
          final seq = i ~/ 4 + 1;
          final chunk = bytes.sublist(i, math.min(i + 4, bytes.length));
          lines.add('4902${_hex2(seq)}${chunk.map(_hex2).join()}');
        }
        return [_ok(lines.join('\r'), 25)];
      default:
        break;
    }
    if (cmd.startsWith('01') && cmd.length == 4) {
      final r = _mode01(cmd, values);
      if (r != null) return [_ok(r, 8)];
      return [_ok('NO DATA', 10)];
    }
    return [_ok('?', 5)];
  }

  MockObdTransport transport() => MockObdTransport(
    responder: respond,
    bondedDevices: const [
      BondedObdDevice(name: 'OBDII (демо)', address: 'DEMO-OBDII'),
    ],
  );
}

/// Convenience for tests: a responder with numeric static sensors.
Map<String, double> demoMetricValuesAt({required double seconds}) {
  final responder = DemoObdResponder(clock: _FrozenClock(seconds));
  return responder._values();
}

class _FrozenClock extends AppClock {
  _FrozenClock(this.seconds);
  final double seconds;
  @override
  int nowMonoUs() => (seconds * 1000000).round();
  @override
  int nowUtcMs() => 1700000000000 + (seconds * 1000).round();
}
