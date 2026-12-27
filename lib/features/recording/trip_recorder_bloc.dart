import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/database/app_database.dart';
import '../../core/recording/recording_service.dart';

enum TripRecorderStatus {
  idle,
  starting,
  recording,
  stopping,
  completed,
  error,
}

sealed class TripRecorderEvent {
  const TripRecorderEvent();
}

class RecorderStarted extends TripRecorderEvent {
  const RecorderStarted({required this.vehicleId, required this.demo});
  final int vehicleId;
  final bool demo;
}

class RecorderStopRequested extends TripRecorderEvent {
  const RecorderStopRequested();
}

class RecorderAutoStopRequested extends TripRecorderEvent {
  const RecorderAutoStopRequested();
}

class RecorderCompletionConsumed extends TripRecorderEvent {
  const RecorderCompletionConsumed();
}

class RecorderErrorDismissed extends TripRecorderEvent {
  const RecorderErrorDismissed();
}

class RecorderRecoveryRequested extends TripRecorderEvent {
  const RecorderRecoveryRequested();
}

class _SnapshotEvent extends TripRecorderEvent {
  const _SnapshotEvent(this.snapshot);
  final RecordingSnapshot snapshot;
}

class TripRecorderState {
  const TripRecorderState({
    this.status = TripRecorderStatus.idle,
    this.snapshot,
    this.completedTrip,
    this.errorCode,
    this.errorMessage,
    this.recoveredTrips = const [],
  });

  final TripRecorderStatus status;
  final RecordingSnapshot? snapshot;
  final Trip? completedTrip;
  int? get completedTripId => completedTrip?.id;
  final String? errorCode;
  final String? errorMessage;
  final List<Trip> recoveredTrips;

  bool get isActive =>
      status == TripRecorderStatus.recording ||
      status == TripRecorderStatus.starting;
  bool get isBusy =>
      status == TripRecorderStatus.starting ||
      status == TripRecorderStatus.stopping;
}

/// Presentation state machine around [RecordingService]. All state changes
/// happen inside event handlers; stream notifications are re-dispatched as
/// internal events so a slow start and a notification stop can't interleave.
class TripRecorderBloc extends Bloc<TripRecorderEvent, TripRecorderState> {
  TripRecorderBloc(this.service) : super(const TripRecorderState()) {
    _snapshotSub = service.snapshots.listen((s) {
      if (!isClosed) add(_SnapshotEvent(s));
    }, onError: (_) {});
    _stopRequestSub = service.stopRequests.listen((_) {
      if (!isClosed) add(const RecorderAutoStopRequested());
    }, onError: (_) {});
    on<RecorderStarted>(_onStarted);
    on<_SnapshotEvent>(_onSnapshot);
    on<RecorderStopRequested>(_onStopRequested);
    on<RecorderAutoStopRequested>(_onAutoStop);
    on<RecorderCompletionConsumed>(_onCompletionConsumed);
    on<RecorderErrorDismissed>(_onErrorDismissed);
    on<RecorderRecoveryRequested>(_onRecoveryRequested);
  }

  final RecordingService service;
  StreamSubscription<RecordingSnapshot>? _snapshotSub;
  StreamSubscription<void>? _stopRequestSub;
  bool _pendingAutoStop = false;

  String _errorText(Object e, {required bool start}) => e is RecordingException
      ? e.message
      : (start
            ? 'Не удалось начать запись: $e'
            : 'Не удалось завершить запись: $e');

  String _errorCode(Object e) =>
      e is RecordingException ? e.code : 'recording_error';

  Future<void> _onStarted(
    RecorderStarted event,
    Emitter<TripRecorderState> emit,
  ) async {
    if (state.status != TripRecorderStatus.idle &&
        state.status != TripRecorderStatus.error) {
      return;
    }
    emit(
      TripRecorderState(
        status: TripRecorderStatus.starting,
        snapshot: state.snapshot,
        recoveredTrips: state.recoveredTrips,
      ),
    );
    try {
      await service.start(vehicleId: event.vehicleId, demo: event.demo);
      if (state.status == TripRecorderStatus.starting) {
        final snap = service.currentSnapshot;
        emit(
          TripRecorderState(
            status: snap.phase == RecordingPhase.recording
                ? TripRecorderStatus.recording
                : TripRecorderStatus.idle,
            snapshot: snap,
            recoveredTrips: state.recoveredTrips,
          ),
        );
      }
      if (_pendingAutoStop && service.isRecording) {
        _pendingAutoStop = false;
        add(const RecorderStopRequested());
      }
    } on RecordingException catch (e) {
      emit(
        TripRecorderState(
          status: TripRecorderStatus.error,
          snapshot: state.snapshot,
          errorCode: e.code,
          errorMessage: e.message,
          recoveredTrips: state.recoveredTrips,
        ),
      );
    } catch (e) {
      emit(
        TripRecorderState(
          status: TripRecorderStatus.error,
          snapshot: state.snapshot,
          errorCode: _errorCode(e),
          errorMessage: _errorText(e, start: true),
          recoveredTrips: state.recoveredTrips,
        ),
      );
    }
  }

  void _onSnapshot(_SnapshotEvent event, Emitter<TripRecorderState> emit) {
    final snapshot = event.snapshot;
    switch (state.status) {
      case TripRecorderStatus.starting:
        if (snapshot.phase == RecordingPhase.recording) {
          emit(
            TripRecorderState(
              status: TripRecorderStatus.recording,
              snapshot: snapshot,
              recoveredTrips: state.recoveredTrips,
            ),
          );
        }
      case TripRecorderStatus.recording:
        if (snapshot.phase == RecordingPhase.stopping) {
          emit(
            TripRecorderState(
              status: TripRecorderStatus.stopping,
              snapshot: snapshot,
              recoveredTrips: state.recoveredTrips,
            ),
          );
        } else {
          emit(
            TripRecorderState(
              status: TripRecorderStatus.recording,
              snapshot: snapshot,
              recoveredTrips: state.recoveredTrips,
            ),
          );
        }
      case TripRecorderStatus.stopping:
        emit(
          TripRecorderState(
            status: TripRecorderStatus.stopping,
            snapshot: snapshot,
            recoveredTrips: state.recoveredTrips,
          ),
        );
      default:
        break;
    }
  }

  Future<void> _onStopRequested(
    RecorderStopRequested event,
    Emitter<TripRecorderState> emit,
  ) => _finishStop(emit);

  Future<void> _onAutoStop(
    RecorderAutoStopRequested event,
    Emitter<TripRecorderState> emit,
  ) async {
    if (state.status == TripRecorderStatus.starting) {
      // Notification stop arrived while permissions/session were still
      // starting. Stop as soon as start finishes; _onStarted picks this up.
      _pendingAutoStop = true;
      return;
    }
    await _finishStop(emit);
  }

  Future<void> _finishStop(Emitter<TripRecorderState> emit) async {
    if (state.status != TripRecorderStatus.recording &&
        state.status != TripRecorderStatus.starting) {
      return;
    }
    emit(
      TripRecorderState(
        status: TripRecorderStatus.stopping,
        snapshot: state.snapshot ?? service.currentSnapshot,
        recoveredTrips: state.recoveredTrips,
      ),
    );
    try {
      final trip = await service.stop();
      if (trip != null) {
        emit(
          TripRecorderState(
            status: TripRecorderStatus.completed,
            snapshot: service.currentSnapshot,
            completedTrip: trip,
            recoveredTrips: state.recoveredTrips,
          ),
        );
      } else {
        emit(
          TripRecorderState(
            status: TripRecorderStatus.error,
            snapshot: service.currentSnapshot,
            errorCode: 'no_active_trip',
            errorMessage: 'Активная запись не найдена',
            recoveredTrips: state.recoveredTrips,
          ),
        );
      }
    } catch (e) {
      emit(
        TripRecorderState(
          status: TripRecorderStatus.error,
          snapshot: service.currentSnapshot,
          errorCode: _errorCode(e),
          errorMessage: _errorText(e, start: false),
          recoveredTrips: state.recoveredTrips,
        ),
      );
    }
  }

  void _onCompletionConsumed(
    RecorderCompletionConsumed event,
    Emitter<TripRecorderState> emit,
  ) {
    final pending = _pendingAutoStop;
    _pendingAutoStop = false;
    if (pending && service.isRecording) {
      add(const RecorderStopRequested());
    }
    emit(TripRecorderState(recoveredTrips: state.recoveredTrips));
  }

  void _onErrorDismissed(
    RecorderErrorDismissed event,
    Emitter<TripRecorderState> emit,
  ) {
    final pending = _pendingAutoStop;
    _pendingAutoStop = false;
    emit(
      TripRecorderState(
        status: service.isRecording
            ? TripRecorderStatus.recording
            : TripRecorderStatus.idle,
        snapshot: service.currentSnapshot.phase == RecordingPhase.idle
            ? null
            : state.snapshot,
        recoveredTrips: state.recoveredTrips,
      ),
    );
    if (pending && service.isRecording) add(const RecorderStopRequested());
  }

  Future<void> _onRecoveryRequested(
    RecorderRecoveryRequested event,
    Emitter<TripRecorderState> emit,
  ) async {
    try {
      final recovered = await service.recoverInterrupted();
      if (recovered.isNotEmpty) {
        emit(
          TripRecorderState(
            status: state.status,
            snapshot: state.snapshot,
            completedTrip: state.completedTrip,
            recoveredTrips: recovered,
          ),
        );
      }
    } catch (_) {
      // Recovery failure must never prevent app startup.
    }
  }

  @override
  Future<void> close() async {
    await _snapshotSub?.cancel();
    await _stopRequestSub?.cancel();
    return super.close();
  }
}
