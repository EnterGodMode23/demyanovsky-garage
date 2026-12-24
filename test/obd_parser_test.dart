import 'package:demyanovsky_garage/core/obd/diagnostics.dart';
import 'package:demyanovsky_garage/core/obd/pid.dart';
import 'package:demyanovsky_garage/core/obd/response_parser.dart';
import 'package:flutter_test/flutter_test.dart';

String _hex(List<int> bytes) => bytes
    .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
    .join(' ');

String _isotpResponse(List<int> payload, {String id = '7E8'}) {
  final first = payload.sublist(0, 6);
  final lines = <String>[
    '$id 10 ${payload.length.toRadixString(16).padLeft(2, '0').toUpperCase()} ${_hex(first)}',
  ];
  var seq = 1;
  for (var i = 6; i < payload.length; i += 6) {
    final end = i + 6 > payload.length ? payload.length : i + 6;
    lines.add(
      '$id 2${seq.toRadixString(16).toUpperCase()} ${_hex(payload.sublist(i, end))}',
    );
    seq++;
  }
  return lines.join('\r');
}

void main() {
  group('ObdResponseParser', () {
    test(
      'skips echo, line indexes, CR prompts and parses a plain CAN response',
      () {
        final p = ObdResponseParser.parse('010C\r0: 41 0C 0B B8\r\r', '010C');
        expect(p.ok, isTrue);
        expect(p.frames, hasLength(1));
        expect(p.frames.single.service, 0x41);
        expect(p.frames.single.data, [0x0C, 0x0B, 0xB8]);
      },
    );

    test('parses multiple 11-bit CAN frames from different ECUs', () {
      final p = ObdResponseParser.parse(
        '7E8 04 41 0C 0B B8\r7E9 04 41 0C 0B B8\r',
        '010C',
      );
      expect(p.ok, isTrue);
      expect(p.frames, hasLength(2));
      expect(p.frames[0].data, [0x0C, 0x0B, 0xB8]);
      expect(p.frames[1].data, [0x0C, 0x0B, 0xB8]);
    });

    test('parses 29-bit CAN headers', () {
      final p = ObdResponseParser.parse('18DAF110 04 41 0C 1A F8', '010C');
      expect(p.ok, isTrue);
      expect(p.frames.single.data, [0x0C, 0x1A, 0xF8]);
    });

    test('reassembles ISO-TP multi-frame VIN and decodes it', () {
      const vin = 'WBA00000000000001';
      final payload = <int>[0x49, 0x02, 0x01, ...vin.codeUnits];
      final p = ObdResponseParser.parse(_isotpResponse(payload), '0902');
      expect(p.ok, isTrue);
      expect(p.frames, hasLength(1));
      final data = p.frames.single.data;
      expect(data.sublist(0, 2), [0x02, 0x01]);
      expect(data.sublist(2), vin.codeUnits);
      // decodeVin lives in elm327.dart; exercised in obd_test.dart.
    });

    test('handles ELM sequential VIN lines (K-line style)', () {
      const vin = 'WBA00000000000001';
      final b = vin.codeUnits;
      final lines = <String>[
        for (var i = 0; i < b.length; i += 4)
          '4902${(i ~/ 4 + 1).toRadixString(16).padLeft(2, '0').toUpperCase()}'
              '${b.sublist(i, i + 4 > b.length ? b.length : i + 4).map((c) => c.toRadixString(16).padLeft(2, '0')).join().toUpperCase()}',
      ];
      final p = ObdResponseParser.parse(lines.join('\r'), '0902');
      expect(p.ok, isTrue);
      expect(p.frames, hasLength(5));
      expect(
        p.frames.map((f) => String.fromCharCodes(f.data.sublist(2))).join(),
        vin,
      );
    });

    test('incomplete multi-frame and invalid hex are reported', () {
      final vin = 'WBA00000000000001';
      final payload = <int>[0x49, 0x02, 0x01, ...vin.codeUnits];
      final full = _isotpResponse(payload).split('\r');
      final p = ObdResponseParser.parse(full.first, '0902');
      expect(p.ok, isFalse);
      expect(p.error, 'incomplete_frame');

      final odd = ObdResponseParser.parse('410C0B8', '010C');
      expect(odd.ok, isFalse);
      expect(odd.error, 'invalid_hex');
    });

    test('parses KWP2000 / ISO 9141 three-byte header with checksum', () {
      final line = _hex([0x48, 0x6B, 0x10, 0x41, 0x05, 0x7B, 0x00]);
      final p = ObdResponseParser.parse(line, '0105', bus: ObdBus.kwp);
      expect(p.ok, isTrue);
      expect(p.frames.single.data, [0x05, 0x7B]);
    });

    test('parses status lines and error conditions', () {
      final noData = ObdResponseParser.parse('SEARCHING...\rNO DATA\r', '010C');
      expect(noData.ok, isFalse);
      expect(noData.error, 'no_data');
      expect(noData.noData, isTrue);

      final unable = ObdResponseParser.parse('UNABLE TO CONNECT', '0100');
      expect(unable.error, 'unable_to_connect');

      final busErr = ObdResponseParser.parse('CAN ERROR', '0100');
      expect(busErr.error, 'bus_error');

      final negative = ObdResponseParser.parse('7F 01 12', '0100');
      expect(negative.error, 'negative_response');

      final searching = ObdResponseParser.parse(
        'SEARCHING...\rBUS INIT: OK\r41 00 BE 3F A8 13',
        '0100',
      );
      expect(searching.ok, isTrue);
      expect(searching.frames.single.data, [0x00, 0xBE, 0x3F, 0xA8, 0x13]);
    });
  });

  group('PID decoding and bitmasks', () {
    test('decodes metric formulas', () {
      expect(PidRegistry.rpm.decodeFrame([0x0C, 0x0B, 0xB8]), 750.0);
      expect(PidRegistry.speed.decodeFrame([0x0D, 0x50]), 80.0);
      expect(PidRegistry.coolant.decodeFrame([0x05, 0x7B]), 83.0);
      expect(
        PidRegistry.voltage.decodeFrame([0x42, 0x37, 0xFA]),
        closeTo(14.33, 1e-9),
      );
      expect(
        PidRegistry.load.decodeFrame([0x04, 0x80]),
        closeTo(128 * 100 / 255, 1e-9),
      );
      expect(PidRegistry.maf.decodeFrame([0x10, 0x04, 0xD2]), 12.34);
      expect(PidRegistry.stftB1.decodeFrame([0x06, 0x80]), 0.0);
      expect(PidRegistry.ltftB1.decodeFrame([0x07, 0x80]), 0.0);
      expect(PidRegistry.timing.decodeFrame([0x0E, 0x90]), 8.0);
      expect(PidRegistry.fuelRate.decodeFrame([0x5E, 0x01, 0x90]), 20.0);
    });

    test('rejects wrong PID echo and short frames', () {
      expect(PidRegistry.rpm.decodeFrame([0x0D, 0x0B, 0xB8]), isNull);
      expect(PidRegistry.rpm.decodeFrame([0x0C, 0x0B]), isNull);
      expect(PidRegistry.rpm.decodeFrame(const []), isNull);
    });

    test('supported PID bitmask roundtrips', () {
      final frame = [0x00, 0xBE, 0x3F, 0xA8, 0x13];
      final set = parseSupportedPids(frame, 0x00);
      expect(set, {
        1,
        3,
        4,
        5,
        6,
        7,
        11,
        12,
        13,
        14,
        15,
        16,
        17,
        19,
        21,
        28,
        31,
        32,
      });
      expect(buildSupportedPidMask(set, 0x00), [0xBE, 0x3F, 0xA8, 0x13]);
      expect(parseSupportedPids([0x20, 0, 0, 0, 0], 0x00), isEmpty);
      expect(parseSupportedPids([0x20, 0, 0, 0, 0], 0x20), isEmpty);
      final next = buildSupportedPidMask({0x21, 0x40}, 0x20);
      expect(next, [0x80, 0x00, 0x00, 0x01]);
      expect(parseSupportedPids([0x20, ...next], 0x20), {0x21, 0x40});
    });

    test('rough MAF estimates are explicit derived values', () {
      expect(estimateFuelLphFromMaf(14.7), closeTo(3600 / 0.745, 1e-6));
      expect(estimateFuelLphFromMaf(0), isNull);
      expect(estimatePowerHpFromMaf(8), closeTo(10, 1e-9));
      expect(estimatePowerHpFromMaf(2000), 1000);
    });
  });

  group('DTC and monitor decoding', () {
    test('decodes DTC pairs and system letters', () {
      expect(decodeDtc(0x01, 0x33).code, 'P0133');
      expect(decodeDtc(0x04, 0x20).code, 'P0420');
      expect(decodeDtc(0x40, 0x01).code, 'C0001');
      expect(decodeDtc(0x80, 0x01).code, 'B0001');
      expect(decodeDtc(0xC1, 0x23).code, 'U0123');
    });

    test('decodes mode 03 count byte and zero-padded no-code frames', () {
      final ex = ObdResponseParser.parse('43 02 01 33 04 20\r', '03');
      expect(decodeDtcFrames(ex.frames).map((d) => d.code), ['P0133', 'P0420']);

      final none = ObdResponseParser.parse('43 00\r', '03');
      expect(decodeDtcFrames(none.frames), isEmpty);

      // Mode 07 frame carrying one pending code with its count byte omitted.
      final pending = ObdResponseParser.parse('47 01 70\r', '07');
      expect(decodeDtcFrames(pending.frames).map((d) => d.code), ['P0170']);
    });

    test('decodes readiness monitors and MIL', () {
      final frame = [0x01, 0x82, 0x07, 0x65, 0x04];
      final monitor = parseMonitorStatus(frame)!;
      expect(monitor.milOn, isTrue);
      expect(monitor.dtcCount, 2);
      expect(
        monitor.items.firstWhere((i) => i.key == 'misfire').supported,
        isTrue,
      );
      expect(
        monitor.items.firstWhere((i) => i.key == 'fuel_system').supported,
        isTrue,
      );
      expect(
        monitor.items.firstWhere((i) => i.key == 'components').supported,
        isTrue,
      );
      expect(
        monitor.items.firstWhere((i) => i.key == 'catalyst').supported,
        isTrue,
      );
      expect(
        monitor.items.firstWhere((i) => i.key == 'heated_catalyst').supported,
        isFalse,
      );
      expect(
        monitor.items.firstWhere((i) => i.key == 'evap').supported,
        isTrue,
      );
      expect(
        monitor.items.firstWhere((i) => i.key == 'evap').incomplete,
        isTrue,
      );
      expect(
        monitor.items.firstWhere((i) => i.key == 'o2_sensor').supported,
        isTrue,
      );
      expect(
        monitor.items.firstWhere((i) => i.key == 'o2_heater').supported,
        isTrue,
      );
      expect(parseMonitorStatus([0x00, 0, 0, 0, 0]), isNull);
    });
  });
}
