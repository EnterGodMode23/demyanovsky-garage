import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:garage_obd_transport/garage_obd_transport.dart';

import '../../core/clock.dart';
import '../../core/database/app_database.dart';
import '../../core/obd/bluetooth_permission.dart';
import '../../core/obd/demo_obd.dart';
import '../../core/obd/elm327.dart';
import '../../core/obd/obd_session.dart';

typedef ObdTransportFactory = ObdTransport Function({
  required bool demo,
  required AppClock clock,
});

class ConnectRequested {
  const ConnectRequested({
    required this.vehicleId,
    required this.address,
    required this.deviceName,
    this.protocolHint,
    this.demo = false,
  });

  final int vehicleId;
  final String address;
  final String deviceName;
  final String? protocolHint;
  final bool demo;
}

class DisconnectRequested {
  const DisconnectRequested();
}

class _ReconnectEvent {
  const _ReconnectEvent(this.gen, this.reason);
  final int gen;
  final String reason;
}

enum ObdConnectionStatus {
  disconnected,
  connecting,
  adapterConnected,
  initializing,
  connected,
  reconnecting,
  error,
}

class ObdConnectionState {
  const ObdConnectionState({
    this.status = ObdConnectionStatus.disconnected,
    this.demo = false,
    this.adapterName,
    this.address,
    this.errorCode,
    this.errorMessage,
    this.adapterConnected = false,
    this.ecuConnected = false,
    this.adapterVersion,
    this.protocolDescription,
    this.protocolCodeRaw,
    this.protocolNumber,
    this.supportedPids = const {},
    this.reconnectAttempt = 0,
    this.kwpFallbackUsed = false,
  });

  final ObdConnectionStatus status;
  final bool demo;
  final String? adapterName;
  final String? address;
  final String? errorCode;
  final String? errorMessage;
  final bool adapterConnected;
  final bool ecuConnected;
  final String? adapterVersion;
  final String? protocolDescription;
  final String? protocolCodeRaw;
  final int? protocolNumber;
  final Set<int> supportedPids;
  final int reconnectAttempt;
  final bool kwpFallbackUsed;

  bool get isConnected => status == ObdConnectionStatus.connected;
  bool get isBusy =>
      status == ObdConnectionStatus.connecting ||
      status == ObdConnectionStatus.adapterConnected ||
      status == ObdConnectionStatus.initializing ||
      status == ObdConnectionStatus.reconnecting;

  ObdConnectionState copyWith({
    ObdConnectionStatus? status,
    bool? demo,
    String? adapterName,
    String? address,
    String? errorCode,
    String? errorMessage,
    bool? adapterConnected,
    bool? ecuConnected,
    String? adapterVersion,
    String? protocolDescription,
    String? protocolCodeRaw,
    int? protocolNumber,
    Set<int>? supportedPids,
    int? reconnectAttempt,
    bool? kwpFallbackUsed,
    bool clearError = false,
  }) => ObdConnectionState(
    status: status ?? this.status,
    demo: demo ?? this.demo,
    adapterName: adapterName ?? this.adapterName,
    address: address ?? this.address,
    errorCode: clearError ? null : errorCode ?? this.errorCode,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    adapterConnected: adapterConnected ?? this.adapterConnected,
    ecuConnected: ecuConnected ?? this.ecuConnected,
    adapterVersion: adapterVersion ?? this.adapterVersion,
    protocolDescription: protocolDescription ?? this.protocolDescription,
    protocolCodeRaw: protocolCodeRaw ?? this.protocolCodeRaw,
    protocolNumber: protocolNumber ?? this.protocolNumber,
    supportedPids: supportedPids ?? this.supportedPids,
    reconnectAttempt: reconnectAttempt ?? this.reconnectAttempt,
    kwpFallbackUsed: kwpFallbackUsed ?? this.kwpFallbackUsed,
  );
}

/// Owns the single live OBD session and its connection state transitions.
class ObdConnectionBloc extends Bloc<Object, ObdConnectionState> {
  ObdConnectionBloc({
    required this.db,
    required this.clock,
    this.onSessionChanged,
    this.transportFactory,
    BluetoothPermission? bluetoothPermission,
  }) : _bluetoothPermission =
           bluetoothPermission ?? const DeviceBluetoothPermission(),
       super(const ObdConnectionState()) {
    on<ConnectRequested>(_onConnect);
    on<DisconnectRequested>(_onDisconnect);
    on<_ReconnectEvent>(_onReconnect);
  }

  final AppDatabase db;
  final AppClock clock;
  final void Function(ObdSession? session)? onSessionChanged;
  final ObdTransportFactory? transportFactory;
  final BluetoothPermission _bluetoothPermission;

  final ObdLogBuffer _log = ObdLogBuffer();
  ObdLogBuffer get log => _log;

  /// Requests BLUETOOTH_CONNECT on Android 12+. Demo mode never touches the
  /// Bluetooth permission or hardware.
  Future<BluetoothPermissionStatus> requestBluetoothPermission({
    required bool demo,
  }) async {
    if (demo) return BluetoothPermissionStatus.granted;
    return _bluetoothPermission.request();
  }

  Future<void> openAppSettings() => _bluetoothPermission.openAppSettings();

  /// Lists paired Classic SPP devices. In explicit demo mode this returns the
  /// synthetic adapter instead of touching Bluetooth hardware.
  Future<List<BondedObdDevice>> listDevices({required bool demo}) =>
      _newTransport(demo).listBondedDevices();

  Future<bool> bluetoothEnabled({required bool demo}) =>
      _newTransport(demo).isBluetoothEnabled();

  ObdSession? _session;
  ObdSession? get session => _session;

  StreamSubscription<ObdFailureEvent>? _failureSub;
  ConnectRequested? _lastRequest;
  int _generation = 0;
  bool _busy = false;
  bool _reconnectRunning = false;

  void _emitSafe(Emitter<ObdConnectionState> emit, ObdConnectionState next) {
    if (!isClosed) emit(next);
  }

  ObdTransport _newTransport(bool demo) =>
      transportFactory?.call(demo: demo, clock: clock) ??
      (demo
          ? DemoObdResponder(clock: clock).transport()
          : RfcommObdTransport());

  ObdSession _createSession(ConnectRequested request) {
    final demo = request.demo;
    return ObdSession(
      transport: _newTransport(demo),
      clock: clock,
      source: demo ? 'demo_obd' : 'obd',
      demo: demo,
      vehicleId: request.vehicleId,
      log: _log,
    );
  }

  Future<void> _onConnect(
    ConnectRequested event,
    Emitter<ObdConnectionState> emit,
  ) async {
    if (_busy || _reconnectRunning || state.isBusy || state.isConnected) return;
    _busy = true;
    final gen = ++_generation;
    _lastRequest = event;
    try {
      await _failureSub?.cancel();
      _failureSub = null;
      final old = _session;
      _session = null;
      if (old != null) {
        onSessionChanged?.call(null);
        await old.dispose();
      }
      _log.clear();
      _emitSafe(
        emit,
        ObdConnectionState(
          status: ObdConnectionStatus.connecting,
          demo: event.demo,
          adapterName: event.deviceName,
          address: event.address,
          errorCode: null,
          errorMessage: null,
        ),
      );
      final session = _createSession(event);
      _session = session;
      onSessionChanged?.call(session);
      _listenFailures(session, gen);
      await _connectInternal(session, event, gen, emit);
    } finally {
      if (gen == _generation) _busy = false;
    }
  }

  void _listenFailures(ObdSession session, int gen) {
    _failureSub?.cancel();
    _failureSub = session.failures.listen((f) {
      if (gen != _generation || isClosed) return;
      if (state.status == ObdConnectionStatus.connected) {
        add(_ReconnectEvent(gen, f.code));
      }
    });
  }

  Future<void> _onReconnect(
    _ReconnectEvent event,
    Emitter<ObdConnectionState> emit,
  ) => _autoReconnect(event.gen, event.reason, emit);

  Future<bool> _connectInternal(
    ObdSession session,
    ConnectRequested event,
    int gen,
    Emitter<ObdConnectionState> emit, {
    bool auto = false,
  }) async {
    try {
      final init = await session.connect(
        event.address,
        protocolHint: event.protocolHint,
        kwpFallback: true,
        timeout: const Duration(seconds: 8),
        onStage: (stage) {
          if (gen != _generation || isClosed) return;
          final next = switch (stage) {
            ObdConnectStage.connecting => ObdConnectionStatus.connecting,
            ObdConnectStage.adapterConnected =>
              ObdConnectionStatus.adapterConnected,
            ObdConnectStage.initializing => ObdConnectionStatus.initializing,
            ObdConnectStage.ecuConnected => ObdConnectionStatus.connected,
          };
          emit(
            state.copyWith(
              status: next,
              adapterConnected:
                  stage.index >= ObdConnectStage.adapterConnected.index,
              ecuConnected: stage == ObdConnectStage.ecuConnected,
              clearError: true,
            ),
          );
        },
      );
      if (gen != _generation || isClosed) return false;
      await _rememberAdapter(event);
      session.startPolling();
      emit(
        state.copyWith(
          status: ObdConnectionStatus.connected,
          adapterConnected: true,
          ecuConnected: true,
          adapterVersion: init.adapterVersion,
          protocolDescription: init.protocolDescription,
          protocolCodeRaw: init.protocolCodeRaw,
          protocolNumber: init.protocolNumber,
          supportedPids: init.supportedPids,
          kwpFallbackUsed: init.kwpFallbackUsed,
          reconnectAttempt: 0,
          clearError: true,
        ),
      );
      return true;
    } on ObdConnectException catch (e) {
      if (gen != _generation || isClosed) return false;
      emit(
        state.copyWith(
          status: ObdConnectionStatus.error,
          errorCode: e.code,
          errorMessage: e.message,
          adapterConnected: e.adapterConnected,
          ecuConnected: false,
        ),
      );
      return false;
    } on ElmException catch (e) {
      if (gen != _generation || isClosed) return false;
      emit(
        state.copyWith(
          status: ObdConnectionStatus.error,
          errorCode: e.code,
          errorMessage: e.message.isEmpty ? 'Ошибка протокола OBD' : e.message,
          adapterConnected: false,
          ecuConnected: false,
        ),
      );
      return false;
    } catch (e) {
      if (gen != _generation || isClosed) return false;
      emit(
        state.copyWith(
          status: ObdConnectionStatus.error,
          errorCode: 'connect_failed',
          errorMessage: auto
              ? 'Не удалось восстановить соединение: $e'
              : 'Ошибка подключения: $e',
          adapterConnected: false,
          ecuConnected: false,
        ),
      );
      return false;
    }
  }

  Future<void> _rememberAdapter(ConnectRequested event) async {
    try {
      final existing = await db.findAdapter(event.vehicleId, event.address);
      if (existing == null) {
        await db.insertAdapter(
          AdapterProfilesCompanion.insert(
            vehicleId: event.vehicleId,
            name: event.deviceName,
            address: event.address,
            protocolHint: Value(event.protocolHint),
            createdAtUtcMs: clock.nowUtcMs(),
          ),
        );
      } else if (existing.name != event.deviceName) {
        await db.updateAdapterName(existing.id, event.deviceName);
      }
    } catch (_) {
      // A profile bookkeeping failure must not tear down a live OBD session.
    }
  }

  Future<void> _autoReconnect(
    int gen,
    String reason,
    Emitter<ObdConnectionState> emit,
  ) async {
    if (_reconnectRunning || state.status != ObdConnectionStatus.connected) {
      return;
    }
    final request = _lastRequest;
    if (request == null) return;
    _reconnectRunning = true;
    try {
      for (var attempt = 1; attempt <= 2; attempt++) {
        if (gen != _generation || isClosed) return;
        _emitSafe(
          emit,
          state.copyWith(
            status: ObdConnectionStatus.reconnecting,
            reconnectAttempt: attempt,
            errorCode: reason,
            errorMessage:
                'Связь с адаптером потеряна. Переподключение $attempt/2…',
            ecuConnected: false,
          ),
        );
        await Future<void>.delayed(
          Duration(milliseconds: attempt == 1 ? 500 : 1500),
        );
        if (gen != _generation || isClosed) return;
        await _failureSub?.cancel();
        _failureSub = null;
        final old = _session;
        _session = null;
        if (old != null) {
          onSessionChanged?.call(null);
          await old.dispose();
        }
        final session = _createSession(request);
        _session = session;
        onSessionChanged?.call(session);
        _listenFailures(session, gen);
        final ok = await _connectInternal(
          session,
          request,
          gen,
          emit,
          auto: true,
        );
        if (ok) return;
        if (gen != _generation || isClosed) return;
      }
      if (gen == _generation && !isClosed) {
        _emitSafe(
          emit,
          state.copyWith(
            status: ObdConnectionStatus.error,
            errorCode: state.errorCode ?? 'reconnect_failed',
            errorMessage: 'Не удалось восстановить связь после двух попыток. GPS/IMU-запись не прервана.',
            ecuConnected: false,
          ),
        );
      }
    } finally {
      _reconnectRunning = false;
    }
  }

  Future<void> _onDisconnect(
    DisconnectRequested event,
    Emitter<ObdConnectionState> emit,
  ) async {
    _generation++;
    _busy = false;
    await _failureSub?.cancel();
    _failureSub = null;
    final old = _session;
    _session = null;
    if (old != null) {
      onSessionChanged?.call(null);
      await old.dispose();
    }
    _emitSafe(emit, const ObdConnectionState());
  }

  @override
  Future<void> close() async {
    _generation++;
    await _failureSub?.cancel();
    await _session?.dispose();
    return super.close();
  }
}
