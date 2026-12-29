import 'dart:async';
import 'dart:convert';

import 'package:demyanovsky_garage/core/database/app_database.dart';
import 'package:demyanovsky_garage/core/obd/demo_obd.dart';
import 'package:demyanovsky_garage/core/obd/elm327.dart';
import 'package:demyanovsky_garage/core/obd/obd_scheduler.dart';
import 'package:demyanovsky_garage/core/obd/obd_session.dart';
import 'package:demyanovsky_garage/core/obd/pid.dart';
import 'package:demyanovsky_garage/core/obd/response_parser.dart';
import 'package:demyanovsky_garage/core/recording/export_service.dart';
import 'package:demyanovsky_garage/features/diagnostics/diagnostics_cubit.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garage_obd_transport/garage_obd_transport.dart';

import 'support/fakes.dart';

Future<void> _waitFor(
  bool Function() condition, {
  Duration timeout = const Duration(seconds: 4),
}) async {
  final sw = Stopwatch()..start();
  while (!condition()) {
    if (sw.elapsed > timeout) fail('condition not met within $timeout');
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

Future<ObdSession> _connectDemo(FakeClock clock) async {
  final demo = DemoObdResponder(clock: clock);
  final transport = MockObdTransport(
    latency: Duration.zero,
    responder: demo.respond,
    bondedDevices: const [
      BondedObdDevice(name: 'OBDII (демо)', address: 'DEMO-OBDII'),
    ],
  );
  final session = ObdSession(transport: transport, clock: clock, demo: true);
  await session.connect('DEMO-OBDII');
  return session;
}

void main() {
  test('slow OBD polling continues to read the less frequent PIDs', () async {
    final clock = FakeClock();
    const pids = [
      PidRegistry.rpm,
      PidRegistry.speed,
      PidRegistry.coolant,
      PidRegistry.voltage,
      PidRegistry.load,
      PidRegistry.stftB1,
    ];
    final completed = Completer<void>();
    final readings = <String>[];
    final scheduler = ObdScheduler(
      pids: pids,
      clock: clock,
      wait: (duration) async => clock.advance(duration),
      execute: (pid) async {
        clock.advance(const Duration(milliseconds: 254));
        return PidReading(
          pid: pid.pid,
          name: pid.name,
          unit: pid.unit,
          value: 1,
          status: PidStatus.valid,
          tsUtcMs: clock.nowUtcMs(),
          monoUs: clock.nowMonoUs(),
          source: 'obd',
        );
      },
      onReading: (reading) {
        readings.add(reading.pid);
        if (clock.nowMonoUs() >= 20 * Duration.microsecondsPerSecond &&
            !completed.isCompleted) {
          completed.complete();
        }
      },
    );
    addTearDown(scheduler.stop);
    scheduler.start();
    await completed.future;
    await scheduler.stop();

    expect(readings.take(pids.length), pids.map((pid) => pid.pid));
    for (final pid in pids) {
      expect(
        readings.where((reading) => reading == pid.pid).length,
        greaterThan(1),
        reason: 'repeat polling for ${pid.pid}',
      );
    }
  });

  group('ELM327 safety and init', () {
    for (final directReadWorks in [true, false]) {
      test('KWP with a sparse mask, direct reads: $directReadWorks', () async {
        final commands = <String>[];
        final transport = MockObdTransport(
          latency: Duration.zero,
          bondedDevices: const [
            BondedObdDevice(name: 'KWP', address: 'KWP-OBD'),
          ],
          responder: (cmd) {
            commands.add(cmd);
            final reply = switch (cmd) {
              'ATZ' => 'ELM327 v2.1',
              'ATDP' => 'ISO 14230-4 (KWP FAST)',
              'ATDPN' => 'A5',
              '0100' => '410080180011',
              '0120' => '412000000001',
              '0140' => '414000000000',
              '010C' => '410C0FA0',
              '010D' => '410D00',
              '0105' => directReadWorks ? '7F0112\r410581' : 'NO DATA',
              '0142' => directReadWorks ? '414238DA\r7F0112' : '7F0112',
              'ATRV' => '13.7V',
              _ => cmd.startsWith('AT') ? 'OK' : 'NO DATA',
            };
            return [MockReply('$reply\r\r>')];
          },
        );
        final session = ObdSession(transport: transport, clock: FakeClock());
        addTearDown(session.dispose);
        final init = await session.connect('KWP-OBD');
        expect(init.supportedPids, {1, 0x0C, 0x0D, 0x1C, 0x20, 0x40});
        expect(commands.where((cmd) => cmd == '0105' || cmd == '0142'), [
          '0105',
          '0142',
        ]);
        final readings = <String, PidReading>{};
        final subscription = session.readings.listen(
          (r) => readings[r.pid] = r,
        );
        addTearDown(subscription.cancel);
        session.startPolling();
        await _waitFor(() => readings.length >= (directReadWorks ? 4 : 3));
        await session.stopPolling();
        expect(readings['010C']?.value, 1000);
        expect(readings['010D']?.value, 0);
        if (directReadWorks) {
          expect(readings['0105']?.value, 89);
          expect(readings['0142']?.value, 14.554);
          expect(commands, isNot(contains('ATRV')));
        } else {
          expect(readings['ATRV']?.value, 13.7);
          expect(readings['ATRV']?.source, 'obd_adapter');
          expect(commands.where((cmd) => cmd == '0105' || cmd == '0142'), [
            '0105',
            '0142',
          ]);
        }
      });
    }

    test('read-only whitelist rejects arbitrary, write and clear commands', () {
      expect(ElmWhitelist.allowsAt('atz'), isTrue);
      expect(ElmWhitelist.allowsAt('ATSH7E0'), isFalse);
      expect(ElmWhitelist.allowsAt('ATMA'), isFalse);
      expect(ElmWhitelist.allowsObd('010C'), isTrue);
      expect(ElmWhitelist.allowsObd('03'), isTrue);
      expect(ElmWhitelist.allowsObd('04'), isFalse);
      expect(ElmWhitelist.allowsObd('0200'), isFalse);
      expect(ElmWhitelist.allowsObd('020C00'), isTrue);
      expect(ElmWhitelist.allowsObd('020C01'), isFalse);
      expect(ElmWhitelist.allowsObd('022F00'), isFalse);
      expect(ElmWhitelist.allowsObd('2F'), isFalse);
      expect(ElmWhitelist.allowsObd('010C;04'), isFalse);

      final clock = FakeClock();
      final client = Elm327Client(
        transport: MockObdTransport(latency: Duration.zero),
        clock: clock,
      );
      expect(() => client.sendAt('ATSH7E0'), throwsArgumentError);
      expect(() => client.sendObd('04'), throwsArgumentError);
      expect(() => client.sendObd('2F'), throwsArgumentError);
    });

    test(
      'KWP fallback is bounded and only switches to ATSP5 after a failed probe',
      () async {
        var fallbackApplied = false;
        final transport = MockObdTransport(
          latency: Duration.zero,
          bondedDevices: const [
            BondedObdDevice(name: 'KWP', address: 'KWP-OBD'),
          ],
          responder: (cmd) {
            switch (cmd) {
              case 'ATZ':
                return const [MockReply('ELM327 v1.5\r\r>')];
              case 'ATSP5':
                fallbackApplied = true;
                return const [MockReply('OK\r\r>')];
              case 'ATDP':
                return const [MockReply('ISO 14230-4 (KWP FAST)\r\r>')];
              case 'ATDPN':
                return const [MockReply('A5\r\r>')];
              case '0100':
                return fallbackApplied
                    ? const [MockReply('41 00 BE 3F A8 13\r\r>')]
                    : const [MockReply('NO DATA\r\r>')];
              case '0120':
                return const [
                  MockReply('41 20 80 00 00 00\r41 20 00 00 00 01\r\r>'),
                ];
              case '0140':
                return const [MockReply('41 40 00 00 00 00\r\r>')];
              default:
                return cmd.startsWith('AT')
                    ? const [MockReply('OK\r\r>')]
                    : const [MockReply('NO DATA\r\r>')];
            }
          },
        );
        final client = Elm327Client(transport: transport, clock: FakeClock());
        await transport.connect('KWP-OBD');
        final init = await client.initialize(kwpFallback: true);
        expect(init.kwpFallbackUsed, isTrue);
        expect(init.protocolNumber, 5);
        expect(init.bus, ObdBus.kwp);
        expect(
          init.supportedPids,
          containsAll([0x01, 0x03, 0x0C, 0x20, 0x21, 0x40]),
        );
        expect(client.bus, ObdBus.kwp);
      },
    );

    test(
      'without fallback a failed first probe surfaces as ECU init error',
      () async {
        final transport = MockObdTransport(
          latency: Duration.zero,
          bondedDevices: const [
            BondedObdDevice(name: 'KWP', address: 'KWP-OBD'),
          ],
          responder: (cmd) {
            if (cmd == 'ATZ') return const [MockReply('ELM327 v1.5\r\r>')];
            if (cmd.startsWith('AT')) return const [MockReply('OK\r\r>')];
            return const [MockReply('NO DATA\r\r>')];
          },
        );
        final session = ObdSession(transport: transport, clock: FakeClock());
        await expectLater(
          session.connect('KWP-OBD', kwpFallback: false),
          throwsA(
            isA<ObdConnectException>()
                .having((e) => e.code, 'code', 'no_data')
                .having((e) => e.stage, 'stage', 'ecu')
                .having((e) => e.adapterConnected, 'adapterConnected', true),
          ),
        );
        expect(session.isAdapterConnected, isTrue);
        expect(session.isEcuConnected, isFalse);
        await session.dispose();
      },
    );

    test(
      'missing reply times out, marks link desynchronised and never hangs',
      () async {
        final transport = MockObdTransport(latency: Duration.zero);
        final client = Elm327Client(transport: transport, clock: FakeClock());
        await transport.connect('MOCK-OBDII');
        final sw = Stopwatch()..start();
        await expectLater(
          client.sendObd('010C', timeout: const Duration(milliseconds: 80)),
          throwsA(isA<ElmException>().having((e) => e.code, 'code', 'timeout')),
        );
        expect(sw.elapsed, lessThan(const Duration(seconds: 2)));
        expect(client.isDesynced, isTrue);
      },
    );

    test('protocol number parsing handles auto-detected A-prefixed and plain codes', () {
      expect(parseProtocolNumber('A6'), 6);
      expect(parseProtocolNumber('A5\n'), 5);
      expect(parseProtocolNumber('3'), 3);
      expect(parseProtocolNumber('A0'), 0);
      expect(parseProtocolNumber(''), isNull);
      expect(busFromProtocol(6), ObdBus.can11);
      expect(busFromProtocol(7), ObdBus.can29);
      expect(busFromProtocol(5), ObdBus.kwp);
      expect(busFromProtocol(null, hint: 'ISO 14230-4'), ObdBus.kwp);
    });

    test('raw log export preserves VIN and masks MAC addresses', () async {
      final log = ObdLogBuffer(maxEntries: 2);
      log.add('tz', 'first', tsUtcMs: 1);
      log.add('tx', 'ATZ', tsUtcMs: 2);
      log.add(
        'rx',
        'ELM327\r\nVIN WBA00000000000001 MAC AA:BB:CC:DD:EE:FF',
        tsUtcMs: 3,
        monoUs: 1500,
      );
      expect(log.snapshot, hasLength(2));
      final text = buildRawLog(log);
      expect(text, contains('WBA00000000000001'));
      expect(text, contains('[MAC]'));
      expect(text, isNot(contains('AA:BB:CC:DD:EE:FF')));
      expect(text, contains('1.5ms'));
      expect(text, contains('masked'));
      final exported = log.exportText(sensitive: ['elm327']);
      expect(exported, contains('[скрыто]'));
      expect(exported, contains(r'\r\n'));
    });
  });

  group('ObdSession with explicit demo transport', () {
    test('demo init, supported metrics, polling and diagnostics', () async {
      final clock = FakeClock();
      final session = await _connectDemo(clock);
      final init = session.initResult!;
      expect(init.kwpFallbackUsed, isFalse);
      expect(init.protocolNumber, 5);
      expect(init.bus, ObdBus.kwp);
      expect(init.adapterVersion, 'ELM327 V2.1 (DEMO)');
      expect(
        init.supportedPids,
        containsAll([0x0C, 0x0D, 0x05, 0x20, 0x40, 0x5E]),
      );
      expect(
        session.metrics.map((p) => p.pid),
        containsAll(['010C', '010D', '0105', '0142', '0110', '0111']),
      );
      expect(session.isAdapterConnected && session.isEcuConnected, isTrue);

      final readings = <PidReading>[];
      final sub = session.readings.listen(readings.add);
      session.startPolling();
      await _waitFor(
        () => readings.where((r) => r.status == PidStatus.valid).length >= 6,
      );
      final rpm = readings.firstWhere(
        (r) => r.pid == '010C' && r.status == PidStatus.valid,
      );
      expect(rpm.value, isNotNull);
      expect(rpm.value!, greaterThan(500));
      expect(rpm.rawHex, isNotNull);
      expect(rpm.rttMs, isNotNull);
      final speed = readings.firstWhere(
        (r) => r.pid == '010D' && r.status == PidStatus.valid,
      );
      expect(speed.unit, 'км/ч');
      expect(session.schedulerSnapshot.stats.length, session.metrics.length);
      await session.stopPolling();
      await sub.cancel();

      final snap = await session.readDiagnostics();
      expect(snap.demo, isTrue);
      expect(snap.monitor, isNotNull);
      expect(snap.monitor!.milOn, isFalse);
      expect(snap.monitor!.dtcCount, 0);
      expect(snap.storedResult.ok, isTrue);
      expect(snap.storedResult.codes, isEmpty);
      expect(snap.pendingResult.codes, isEmpty);
      expect(snap.permanentResult.codes, isEmpty);
      expect(snap.vin, 'WBA00000000000001');
      final rawLog = buildRawLog(session.log);
      expect(rawLog, contains('49020157424130'));
      expect(snap.freezeFrame, isNull);
      expect(jsonEncode(snap.toJson()), contains('"stored"'));
      await session.dispose();
    });

    test(
      'mode 02 freeze frame decodes stored frame 0 and skips NO DATA',
      () async {
        final clock = FakeClock();
        final demo = DemoObdResponder(clock: clock);
        final transport = MockObdTransport(
          latency: Duration.zero,
          bondedDevices: const [
            BondedObdDevice(name: 'OBDII (демо)', address: 'DEMO-OBDII'),
          ],
          responder: (cmd) {
            switch (cmd) {
              case '020400':
                return const [MockReply('42 04 00 33\r\r>')]; // 20 %
              case '020500':
                return const [MockReply('42 05 00 7B\r\r>')]; // 83 °C
              case '020C00':
                return const [MockReply('42 0C 00 2E E0\r\r>')]; // 3000 rpm
              case '020D00':
                return const [MockReply('NO DATA\r\r>')];
              case '020E00':
                return const [MockReply('42 0E 00 90\r\r>')]; // 8°
              default:
                return demo.respond(cmd);
            }
          },
        );
        final session = ObdSession(
          transport: transport,
          clock: clock,
          demo: true,
        );
        addTearDown(session.dispose);
        await session.connect('DEMO-OBDII');

        final snap = await session.readDiagnostics();
        expect(snap.freezeFrame, isNotNull);
        expect(snap.freezeFrame!['Нагрузка, %'], '20');
        expect(snap.freezeFrame!['ОЖ, °C'], '83');
        expect(snap.freezeFrame!['Обороты, об/мин'], '3000');
        expect(snap.freezeFrame!['Угол зажигания, °'], '8');
        expect(snap.freezeFrame!.containsKey('MAF, г/с'), isFalse);
        await session.stopPolling();
      },
    );

    test(
      'diagnostics cubit persists scan and DTC events with JSON snapshot',
      () async {
        final clock = FakeClock();
        final demo = DemoObdResponder(clock: clock);
        final transport = MockObdTransport(
          latency: Duration.zero,
          responder: (cmd) {
            switch (cmd) {
              case '03':
                return const [MockReply('43 02 01 33 04 20\r\r>')];
              case '07':
                return const [MockReply('47 01 01 70\r\r>')];
              case '0A':
                return const [MockReply('4A 01 04 20\r\r>')];
              default:
                return demo.respond(cmd);
            }
          },
        );
        final session = ObdSession(
          transport: transport,
          clock: clock,
          demo: true,
        );
        await session.connect('MOCK-OBDII');

        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final vehicleId = await db.insertVehicle(
          VehiclesCompanion.insert(
            name: 'Test',
            make: 'BMW',
            model: '325i',
            year: 2005,
            engine: 'N52',
            transmission: 'AT',
            drivetrain: 'RWD',
            createdAtUtcMs: clock.utcMs,
          ),
        );
        final cubit = DiagnosticsCubit(db);
        addTearDown(cubit.close);
        final snap = await cubit.read(session: session, vehicleId: vehicleId);
        expect(snap, isNotNull);
        expect(snap!.storedResult.codes.map((d) => d.code), ['P0133', 'P0420']);
        expect(snap.pendingResult.codes.map((d) => d.code), ['P0170']);
        expect(snap.permanentResult.codes.map((d) => d.code), ['P0420']);
        expect(session.isPolling, isTrue);
        await session.stopPolling();
        await session.dispose();

        final events = await db.watchDiagnosticEvents(vehicleId).first;
        expect(events, hasLength(5));
        expect(
          events.where((e) => e.kind == 'dtc').map((e) => e.code),
          containsAll(['P0133', 'P0420', 'P0170']),
        );
        final scan = events.firstWhere((e) => e.kind == 'scan');
        expect(scan.source, 'demo_scan');
        expect(scan.demo, isTrue);
        final decoded = jsonDecode(scan.snapshotJson!) as Map<String, dynamic>;
        expect((decoded['stored'] as Map)['codes'], ['P0133', 'P0420']);
        expect((decoded['pending'] as Map)['codes'], ['P0170']);
        expect((decoded['monitor'] as Map)['milOn'], false);
        expect(scan.description, contains('stored 2, pending 1, permanent 1'));
      },
    );

    test(
      'demo connection without demo flag is impossible through real transport',
      () async {
        // Real RFCOMM transport cannot be constructed as a mock fallback; the
        // plugin's default transport lists no bonded mock device in tests.
        final transport = MockObdTransport(
          latency: Duration.zero,
          bondedDevices: const [],
        );
        final session = ObdSession(transport: transport, clock: FakeClock());
        await expectLater(
          session.connect('MOCK-OBDII'),
          throwsA(
            isA<ObdConnectException>().having(
              (e) => e.code,
              'code',
              'not_bonded',
            ),
          ),
        );
        await session.dispose();
      },
    );
  });
}
