import 'dart:io';

import 'package:demyanovsky_garage/app/app.dart';
import 'package:demyanovsky_garage/app/dependencies.dart';
import 'package:demyanovsky_garage/core/database/app_database.dart';
import 'package:demyanovsky_garage/core/recording/background.dart';
import 'package:demyanovsky_garage/core/recording/export_service.dart';
import 'package:demyanovsky_garage/core/obd/bluetooth_permission.dart';
import 'package:demyanovsky_garage/core/recording/recording_service.dart';
import 'package:demyanovsky_garage/features/connection/obd_connection_bloc.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garage_obd_transport/garage_obd_transport.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

typedef _Env = ({
  AppDependencies deps,
  FakeClock clock,
  AppDatabase db,
  FakeLocationSource location,
  FakeMotionSource motion,
  FakeRecordingBackground background,
  Directory tempDir,
});

Future<_Env> _boot(
  WidgetTester tester, {
  BluetoothPermission? bluetoothPermission,
  ObdTransportFactory? transportFactory,
}) async {
  tester.view.physicalSize = const Size(1600, 2800);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  // The UI is Russian for a Russian device; pin the locale so the test does
  // not depend on the host machine's default locale.
  tester.platformDispatcher.localeTestValue = const Locale('ru');
  tester.platformDispatcher.localesTestValue = const [Locale('ru')];
  addTearDown(tester.platformDispatcher.clearLocaleTestValue);
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);

  final tempDir = Directory.systemTemp.createTempSync('garage_widget_test_');
  final clock = FakeClock();
  final db = AppDatabase(NativeDatabase.memory());
  final location = FakeLocationSource();
  final motion = FakeMotionSource();
  final background = FakeRecordingBackground();
  final recording = RecordingService(
    db: db,
    clock: clock,
    location: location,
    motion: motion,
    background: background,
  );
  // testWidgets runs its body in a FakeAsync zone, so real database/file
  // futures must be resolved with runAsync before pumping the widget tree.
  await tester.runAsync(() async {
    await db.ensureInitialProfile();
    await recording.initialize();
  });
  final deps = AppDependencies(
    clock: clock,
    db: db,
    location: location,
    motion: motion,
    background: background,
    recording: recording,
    exports: ExportService(rootDir: () async => tempDir),
    bluetoothPermission: bluetoothPermission ?? FakeBluetoothPermission(),
    obdTransportFactory: transportFactory,
  );
  addTearDown(() {
    // Fallback cleanup when a test fails before _shutdown runs.
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });
  await tester.pumpWidget(GarageApp(deps: deps));
  return (
    deps: deps,
    clock: clock,
    db: db,
    location: location,
    motion: motion,
    background: background,
    tempDir: tempDir,
  );
}

/// Unmounts the app while the test's fake-async zone is still active, then
/// flushes the zero-delay timers Drift schedules when its stream queries are
/// cancelled. Fakes are disposed in the real zone afterwards.
Future<void> _shutdown(WidgetTester tester, _Env env) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  // Let Drift's async stream-query cancel callbacks settle in the real zone,
  // then pump the fake clock so their zero-delay close timers fire.
  // The in-memory database is released with the test process; awaiting
  // db.close() in the fake-async zone deadlocks on cancelled stream queries.
  await tester.runAsync(() async {
    await env.background.dispose();
    await env.location.dispose();
    await env.motion.dispose();
  });
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 50));
  if (env.tempDir.existsSync()) env.tempDir.deleteSync(recursive: true);
}

Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() condition, {
  String reason = 'condition',
  Duration timeout = const Duration(seconds: 6),
}) async {
  final sw = Stopwatch()..start();
  for (var i = 0; i < 240 && !condition(); i++) {
    if (sw.elapsed > timeout) fail('$reason not met within $timeout');
    await tester.pump(const Duration(milliseconds: 50));
  }
  if (!condition()) fail('$reason not met within $timeout');
  await tester.pump();
}

/// Waits out Material route transitions so the new page is hit-testable.
Future<void> _settleRoute(WidgetTester tester) =>
    tester.pump(const Duration(milliseconds: 400));

bool _hasText(String text) => find.text(text).evaluate().isNotEmpty;

bool _hasTextContaining(String text) =>
    find.textContaining(text).evaluate().isNotEmpty;

class _FailingConnectTransport extends MockObdTransport {
  _FailingConnectTransport()
    : super(
        bondedDevices: const [
          BondedObdDevice(name: 'OBDII', address: 'AA:BB:CC:DD:EE:FF'),
        ],
      );

  @override
  Future<void> connect(
    String address, {
    Duration timeout = const Duration(seconds: 8),
  }) async {
    throw const TransportException('io_error', 'test');
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('home shows the seeded garage profile and entry points', (
    tester,
  ) async {
    final env = await _boot(tester);
    await _pumpUntil(
      tester,
      () => _hasText('Гараж') && _hasText('BMW 325i E90'),
      reason: 'seeded home screen',
    );

    expect(find.text('DEMYANOVSKY GARAGE'), findsOneWidget);
    expect(find.text('BMW 325i E90'), findsOneWidget);
    expect(find.textContaining('BMW 325i E90 · 2005'), findsOneWidget);
    expect(find.text('Drive Recorder'), findsOneWidget);
    expect(find.text('Парковка'), findsOneWidget);
    expect(find.text('Телеметрия OBD'), findsOneWidget);
    expect(find.text('Диагностика'), findsWidgets);
    expect(find.text('Профиль автомобиля не создан'), findsNothing);
    expect(tester.takeException(), isNull);
    await _shutdown(tester, env);
  });

  testWidgets('parking tile opens the parking screen and back returns home', (
    tester,
  ) async {
    final env = await _boot(tester);
    await _pumpUntil(tester, () => _hasText('Парковка'), reason: 'home tiles');

    await tester.tap(find.text('Парковка'));
    await _pumpUntil(
      tester,
      () => _hasText('Зафиксировать место парковки'),
      reason: 'parking screen',
    );
    await _settleRoute(tester);
    expect(find.text('СОХРАНЁННЫЕ ПАРКОВКИ'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(BackButton).last);
    await _pumpUntil(
      tester,
      () => _hasText('Drive Recorder') && _hasText('Гараж'),
      reason: 'home again',
    );
    await _shutdown(tester, env);
  });

  testWidgets(
    'enabling demo mode in settings shows the demo badge and banner on home',
    (tester) async {
      final env = await _boot(tester);
      await _pumpUntil(
        tester,
        () => _hasText('Гараж') && _hasText('BMW 325i E90'),
        reason: 'seeded home',
      );
      expect(_hasTextContaining('Демо-режим включён'), isFalse);

      await tester.tap(find.byTooltip('Настройки'));
      await _pumpUntil(
        tester,
        () => _hasText('ОФОРМЛЕНИЕ') && _hasText('Синтетические данные'),
        reason: 'settings screen',
      );
      await _settleRoute(tester);
      final demoSwitch = find.byType(Switch);
      expect(demoSwitch, findsOneWidget);
      expect(tester.widget<Switch>(demoSwitch).value, isFalse);

      await tester.tap(demoSwitch);
      await _pumpUntil(
        tester,
        () => tester.widget<Switch>(find.byType(Switch)).value,
        reason: 'demo switch on',
      );
      expect(await env.db.getSetting('demo_mode'), 'true');

      await tester.tap(find.byType(BackButton).last);
      await _pumpUntil(
        tester,
        () => _hasTextContaining('Демо-режим включён') && _hasText('ДЕМО'),
        reason: 'demo banner and badge on home',
      );
      await _settleRoute(tester);
      expect(
        find.textContaining('GPS, IMU и OBD-данные синтезируются'),
        findsOneWidget,
      );

      // Turning it back off removes the banner and badge from home.
      await tester.tap(find.byTooltip('Настройки'));
      await _pumpUntil(
        tester,
        () =>
            _hasText('Синтетические данные') &&
            find.byType(Switch).evaluate().isNotEmpty,
        reason: 'settings again',
      );
      await _settleRoute(tester);
      await tester.tap(find.byType(Switch));
      await _pumpUntil(
        tester,
        () => !tester.widget<Switch>(find.byType(Switch)).value,
        reason: 'demo switch off',
      );
      expect(await env.db.getSetting('demo_mode'), isNull);
      await tester.tap(find.byType(BackButton).last);
      await _pumpUntil(
        tester,
        () =>
            _hasText('Drive Recorder') &&
            !_hasTextContaining('Демо-режим включён'),
        reason: 'demo banner gone',
      );
      await _settleRoute(tester);
      expect(find.text('ДЕМО'), findsNothing);
      expect(tester.takeException(), isNull);
      await _shutdown(tester, env);
    },
  );

  testWidgets('bottom navigation opens trips and diagnostics tabs', (
    tester,
  ) async {
    final env = await _boot(tester);
    await _pumpUntil(
      tester,
      () => _hasText('Гараж') && _hasText('BMW 325i E90'),
      reason: 'seeded home',
    );

    await tester.tap(find.text('Поездки').last);
    await _pumpUntil(
      tester,
      () => _hasText('ЖУРНАЛ ПОЕЗДОК'),
      reason: 'trips tab',
    );
    expect(_hasText('Поездок пока нет'), isTrue);

    await tester.tap(find.text('Диагностика').last);
    await _pumpUntil(
      tester,
      () => _hasTextContaining('РЕЖИМЫ 01/03/07/0A/02'),
      reason: 'diagnostics tab',
    );
    expect(tester.takeException(), isNull);
    await _shutdown(tester, env);
  });

  testWidgets(
    'dashboard requests Bluetooth permission, retries and opens readable engineering screen',
    (tester) async {
      final permission = FakeBluetoothPermission(
        status: BluetoothPermissionStatus.denied,
      );
      final transport = MockObdTransport(
        bondedDevices: const [
          BondedObdDevice(name: 'OBDII', address: 'AA:BB:CC:DD:EE:FF'),
        ],
      );
      final env = await _boot(
        tester,
        bluetoothPermission: permission,
        transportFactory: ({required demo, required clock}) => transport,
      );
      await _pumpUntil(
        tester,
        () => _hasText('Гараж') && _hasText('BMW 325i E90'),
        reason: 'seeded home',
      );

      await tester.tap(find.text('Телеметрия OBD'));
      await _pumpUntil(
        tester,
        () => _hasTextContaining('Нужно разрешение на Bluetooth'),
        reason: 'permission denied banner',
      );
      await _settleRoute(tester);
      expect(permission.requestCalls, 1);
      expect(_hasText('OBDII'), isFalse);

      permission.status = BluetoothPermissionStatus.granted;
      await tester.tap(find.text('Повторить'));
      await _pumpUntil(
        tester,
        () => _hasText('OBDII'),
        reason: 'bonded device after retry',
      );
      expect(permission.requestCalls, 2);

      await tester.tap(find.byTooltip('Инженерный режим'));
      await _pumpUntil(
        tester,
        () => _hasText('Инженерный экран'),
        reason: 'engineering screen',
      );
      await _settleRoute(tester);
      expect(
        _hasTextContaining(
          'Только чтение. Приложение не отправляет команды записи/сброса в ЭБУ.',
        ),
        isTrue,
      );
      expect(_hasText('Сессия адаптера'), isTrue);
      expect(tester.takeException(), isNull);
      await _shutdown(tester, env);
    },
  );

  testWidgets('connection failure shows a readable error code', (tester) async {
    final env = await _boot(
      tester,
      transportFactory: ({required demo, required clock}) =>
          _FailingConnectTransport(),
    );
    await _pumpUntil(
      tester,
      () => _hasText('Гараж') && _hasText('BMW 325i E90'),
      reason: 'seeded home',
    );

    await tester.tap(find.text('Телеметрия OBD'));
    await _pumpUntil(tester, () => _hasText('OBDII'), reason: 'device list');
    await _settleRoute(tester);
    await tester.tap(find.text('Подключиться'));
    await _pumpUntil(
      tester,
      () => _hasTextContaining('Ошибка Bluetooth-соединения'),
      reason: 'connection error banner',
    );
    expect(_hasTextContaining('(io_error)'), isTrue);
    expect(_hasTextContaining('Instance of'), isFalse);
    expect(tester.takeException(), isNull);
    await _shutdown(tester, env);
  });

  testWidgets('back on another tab returns home, double back exits app', (
    tester,
  ) async {
    final env = await _boot(tester);
    await _pumpUntil(
      tester,
      () => _hasText('Гараж') && _hasText('BMW 325i E90'),
      reason: 'seeded home',
    );

    final platformCalls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        platformCalls.add(call);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    bool exitCalled() =>
        platformCalls.any((c) => c.method == 'SystemNavigator.pop');

    await tester.tap(find.text('Поездки').last);
    await _pumpUntil(
      tester,
      () => _hasText('ЖУРНАЛ ПОЕЗДОК'),
      reason: 'trips tab',
    );
    await tester.binding.handlePopRoute();
    await _pumpUntil(
      tester,
      () => _hasText('BMW 325i E90'),
      reason: 'back returns to garage tab',
    );
    expect(exitCalled(), isFalse);

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(_hasText('Нажмите «Назад» ещё раз, чтобы выйти'), isTrue);
    expect(exitCalled(), isFalse);

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(exitCalled(), isTrue);
    await _shutdown(tester, env);
  });
}
