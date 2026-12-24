import 'dart:async';

import 'package:demyanovsky_garage/core/database/app_database.dart';
import 'package:demyanovsky_garage/core/recording/background.dart';
import 'package:demyanovsky_garage/core/recording/recording_service.dart';
import 'package:demyanovsky_garage/features/recording/trip_recorder_bloc.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

class _BlockingLocation extends FakeLocationSource {
  final gate = Completer<bool>();

  @override
  Future<bool> ensurePermission() {
    permissionCalls++;
    return gate.future;
  }
}

typedef _Env = ({
  FakeClock clock,
  AppDatabase db,
  FakeLocationSource location,
  FakeMotionSource motion,
  FakeRecordingBackground background,
  RecordingService service,
  TripRecorderBloc bloc,
  int vehicleId,
});

Future<_Env> _env({FakeLocationSource? location}) async {
  final clock = FakeClock();
  final db = AppDatabase(NativeDatabase.memory());
  final vehicleId = await db.insertVehicle(
    VehiclesCompanion.insert(
      name: 'Test car',
      make: 'BMW',
      model: '325i',
      year: 2005,
      engine: 'N52',
      transmission: 'AT',
      drivetrain: 'RWD',
      createdAtUtcMs: clock.utcMs,
    ),
  );
  final loc = location ?? FakeLocationSource();
  final motion = FakeMotionSource();
  final background = FakeRecordingBackground();
  final service = RecordingService(
    db: db,
    clock: clock,
    location: loc,
    motion: motion,
    background: background,
  );
  final bloc = TripRecorderBloc(service);
  addTearDown(() async {
    await bloc.close();
    try {
      await service.stop();
    } catch (_) {}
    await service.dispose();
    await background.dispose();
    await loc.dispose();
    await motion.dispose();
    await db.close();
  });
  return (
    clock: clock,
    db: db,
    location: loc,
    motion: motion,
    background: background,
    service: service,
    bloc: bloc,
    vehicleId: vehicleId,
  );
}

Future<void> _waitFor(
  bool Function() condition, {
  Duration timeout = const Duration(seconds: 4),
  String reason = 'condition',
}) async {
  final sw = Stopwatch()..start();
  while (!condition()) {
    if (sw.elapsed > timeout) fail('$reason not met within $timeout');
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  group('TripRecorderBloc manual flow', () {
    test('start -> recording -> stop -> completed -> completion consumed resets to idle', () async {
      final e = await _env();
      final statuses = <TripRecorderStatus>[];
      final sub = e.bloc.stream.listen((s) => statuses.add(s.status));
      addTearDown(sub.cancel);

      e.bloc.add(RecorderStarted(vehicleId: e.vehicleId, demo: true));
      await _waitFor(
        () => e.bloc.state.status == TripRecorderStatus.recording,
        reason: 'recording',
      );
      expect(e.bloc.state.isActive, isTrue);
      expect(e.bloc.state.snapshot?.tripId, isNotNull);
      expect(e.bloc.state.snapshot?.demo, isTrue);
      expect(e.service.isRecording, isTrue);
      expect(e.motion.startCalls, 1);

      // A second start while recording is ignored.
      e.bloc.add(RecorderStarted(vehicleId: e.vehicleId, demo: true));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(e.service.isRecording, isTrue);
      expect(e.motion.startCalls, 1);

      e.bloc.add(const RecorderStopRequested());
      await _waitFor(
        () => e.bloc.state.status == TripRecorderStatus.completed,
        reason: 'completed',
      );
      final completedId = e.bloc.state.completedTripId;
      expect(completedId, isNotNull);
      expect(e.service.isRecording, isFalse);
      expect(e.motion.stopCalls, 1);
      final trip = await e.db.trip(completedId!);
      expect(trip!.status, 'completed');

      // Stop while idle/completed is a no-op, not an error.
      e.bloc.add(const RecorderStopRequested());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(e.bloc.state.status, TripRecorderStatus.completed);

      e.bloc.add(const RecorderCompletionConsumed());
      await _waitFor(
        () => e.bloc.state.status == TripRecorderStatus.idle,
        reason: 'idle',
      );
      expect(e.bloc.state.completedTripId, isNull);
      expect(e.bloc.state.snapshot, isNull);
      expect(
        statuses,
        containsAllInOrder([
          TripRecorderStatus.starting,
          TripRecorderStatus.recording,
          TripRecorderStatus.stopping,
          TripRecorderStatus.completed,
          TripRecorderStatus.idle,
        ]),
      );
    });

    test(
      'permission failure surfaces a structured error and can be dismissed',
      () async {
        final e = await _env();
        e.location.permissionGranted = false;
        e.bloc.add(RecorderStarted(vehicleId: e.vehicleId, demo: false));
        await _waitFor(
          () => e.bloc.state.status == TripRecorderStatus.error,
          reason: 'error',
        );
        expect(e.bloc.state.errorCode, 'location_permission_denied');
        expect(e.bloc.state.errorMessage, contains('геолокации'));
        expect(e.service.isRecording, isFalse);
        expect(e.bloc.state.isBusy, isFalse);

        e.bloc.add(const RecorderErrorDismissed());
        await _waitFor(
          () => e.bloc.state.status == TripRecorderStatus.idle,
          reason: 'idle',
        );
        expect(e.bloc.state.errorCode, isNull);
        expect(e.bloc.state.errorMessage, isNull);

        // A dismissed error leaves the bloc able to start again.
        e.location.permissionGranted = true;
        e.bloc.add(RecorderStarted(vehicleId: e.vehicleId, demo: false));
        await _waitFor(
          () => e.bloc.state.status == TripRecorderStatus.recording,
          reason: 'recording',
        );
      },
    );

    test(
      'unexpected storage failure while starting maps to a dismissible error',
      () async {
        final e = await _env();
        await e.db.close();
        e.bloc.add(RecorderStarted(vehicleId: e.vehicleId, demo: true));
        await _waitFor(
          () => e.bloc.state.status == TripRecorderStatus.error,
          reason: 'error',
        );
        expect(e.bloc.state.errorCode, 'recording_error');
        expect(e.bloc.state.errorMessage, contains('Не удалось начать запись'));
        expect(e.service.currentSnapshot.phase, RecordingPhase.idle);
        expect(e.service.isRecording, isFalse);

        // Dismissing an unexpected error returns to idle, not a phantom recording.
        e.bloc.add(const RecorderErrorDismissed());
        await _waitFor(
          () => e.bloc.state.status == TripRecorderStatus.idle,
          reason: 'idle',
        );
        expect(e.bloc.state.errorCode, isNull);
      },
    );
  });

  group('TripRecorderBloc notification stop', () {
    test(
      'notification stop during recording auto-stops and completes the trip',
      () async {
        final e = await _env();
        e.bloc.add(RecorderStarted(vehicleId: e.vehicleId, demo: true));
        await _waitFor(
          () => e.bloc.state.status == TripRecorderStatus.recording,
          reason: 'recording',
        );

        e.background.emitStopFromNotification();
        await _waitFor(
          () => e.bloc.state.status == TripRecorderStatus.completed,
          reason: 'auto completed',
        );
        final tripId = e.bloc.state.completedTripId!;
        expect((await e.db.trip(tripId))!.status, 'completed');
        expect(e.service.isRecording, isFalse);
      },
    );

    test('notification stop while still starting stops right after start finishes', () async {
      final location = _BlockingLocation();
      final e = await _env(location: location);
      final statuses = <TripRecorderStatus>[];
      final sub = e.bloc.stream.listen((s) => statuses.add(s.status));
      addTearDown(sub.cancel);

      e.bloc.add(RecorderStarted(vehicleId: e.vehicleId, demo: false));
      await _waitFor(
        () => e.bloc.state.status == TripRecorderStatus.starting,
        reason: 'starting',
      );
      expect(location.permissionCalls, 1);

      // The notification "Стоп" arrives before the permission dialog resolves.
      e.background.emitStopFromNotification();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(e.bloc.state.status, TripRecorderStatus.starting);

      location.gate.complete(true);
      await _waitFor(
        () => e.bloc.state.status == TripRecorderStatus.completed,
        reason: 'completed after start',
      );
      expect(e.service.isRecording, isFalse);
      final tripId = e.bloc.state.completedTripId!;
      expect((await e.db.trip(tripId))!.status, 'completed');
      expect(
        statuses,
        containsAllInOrder([
          TripRecorderStatus.starting,
          TripRecorderStatus.recording,
          TripRecorderStatus.stopping,
          TripRecorderStatus.completed,
        ]),
      );
    });

    test('notification stop when the start fails leaves the bloc in error, not stuck', () async {
      final location = _BlockingLocation();
      final e = await _env(location: location);
      e.bloc.add(RecorderStarted(vehicleId: e.vehicleId, demo: false));
      await _waitFor(
        () => e.bloc.state.status == TripRecorderStatus.starting,
        reason: 'starting',
      );
      e.background.emitStopFromNotification();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      location.gate.complete(false);
      await _waitFor(
        () => e.bloc.state.status == TripRecorderStatus.error,
        reason: 'error',
      );
      expect(e.bloc.state.errorCode, 'location_permission_denied');
      expect(e.service.isRecording, isFalse);
    });
  });

  group('TripRecorderBloc recovery', () {
    test('startup recovery reports interrupted trip once and preserves the rest of state', () async {
      final e = await _env();
      final now = e.clock.utcMs;
      final interruptedId = await e.db.insertTrip(
        TripsCompanion.insert(
          vehicleId: e.vehicleId,
          startedAtUtcMs: now - 60000,
          status: 'recording',
          updatedAtUtcMs: now - 10000,
        ),
      );

      e.bloc.add(const RecorderRecoveryRequested());
      await _waitFor(
        () => e.bloc.state.recoveredTrips.isNotEmpty,
        reason: 'recovered',
      );
      final recovered = e.bloc.state.recoveredTrips.single;
      expect(recovered.id, interruptedId);
      expect(recovered.status, 'interrupted');
      expect(recovered.endedAtUtcMs, now - 10000);
      expect(recovered.error, 'session_interrupted');
      expect(e.bloc.state.status, TripRecorderStatus.idle);

      // A second request finds nothing new and leaves the reported list alone.
      e.bloc.add(const RecorderRecoveryRequested());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(e.bloc.state.recoveredTrips, hasLength(1));

      // Starting a new recording keeps the recovered list for the UI banner.
      e.bloc.add(RecorderStarted(vehicleId: e.vehicleId, demo: true));
      await _waitFor(
        () => e.bloc.state.status == TripRecorderStatus.recording,
        reason: 'recording',
      );
      expect(e.bloc.state.recoveredTrips.single.id, interruptedId);
    });

    test('no recording rows leaves recovered list empty', () async {
      final e = await _env();
      e.bloc.add(const RecorderRecoveryRequested());
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(e.bloc.state.recoveredTrips, isEmpty);
      expect(e.bloc.state.status, TripRecorderStatus.idle);
    });
  });
}
