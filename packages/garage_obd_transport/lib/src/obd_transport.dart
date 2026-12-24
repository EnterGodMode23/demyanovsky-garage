import 'dart:async';
import 'dart:collection';
import 'dart:typed_data';

import 'obd_host_api.g.dart';

/// Classic SPP UUID used by ELM327 adapters.
const sppUuid = '00001101-0000-1000-8000-00805F9B34FB';

class BondedObdDevice {
  const BondedObdDevice({required this.name, required this.address});
  final String name;
  final String address;
}

class TransportException implements Exception {
  const TransportException(this.code, [this.message = '']);
  final String code;
  final String message;

  @override
  String toString() =>
      'TransportException($code${message.isEmpty ? '' : ': $message'})';
}

class TransportChunk {
  const TransportChunk(this.bytes, {this.closed = false, this.errorCode});
  const TransportChunk.closed(this.errorCode) : bytes = const [], closed = true;

  final List<int> bytes;
  final bool closed;
  final String? errorCode;
  bool get isTimeout => bytes.isEmpty && !closed;
}

/// Byte-stream transport boundary. Implementations own no protocol logic.
abstract class ObdTransport {
  Future<bool> isBluetoothEnabled();
  Future<List<BondedObdDevice>> listBondedDevices();
  Future<void> connect(
    String address, {
    Duration timeout = const Duration(seconds: 8),
  });
  Future<void> disconnect();
  Future<bool> isConnected();
  Future<void> write(
    List<int> bytes, {
    Duration timeout = const Duration(seconds: 2),
  });
  Future<TransportChunk> read({
    Duration timeout = const Duration(milliseconds: 150),
  });
}

/// Android Classic RFCOMM transport backed by the Pigeon host API.
class RfcommObdTransport implements ObdTransport {
  RfcommObdTransport({ObdHostApi? api}) : _api = api ?? ObdHostApi();

  final ObdHostApi _api;

  @override
  Future<bool> isBluetoothEnabled() => _api.isBluetoothEnabled();

  @override
  Future<List<BondedObdDevice>> listBondedDevices() async {
    final result = await _api.listBondedDevices();
    if (result.errorCode != null) {
      throw TransportException(result.errorCode!, result.errorMessage ?? '');
    }
    return [
      for (final d in result.devices)
        BondedObdDevice(name: d.name, address: d.address),
    ];
  }

  @override
  Future<void> connect(
    String address, {
    Duration timeout = const Duration(seconds: 8),
  }) async {
    final result = await _api.connect(address, sppUuid, timeout.inMilliseconds);
    if (!result.ok) {
      throw TransportException(
        result.errorCode ?? 'connect_failed',
        result.errorMessage ?? '',
      );
    }
  }

  @override
  Future<void> disconnect() => _api.disconnect();

  @override
  Future<bool> isConnected() => _api.isConnected();

  @override
  Future<void> write(
    List<int> bytes, {
    Duration timeout = const Duration(seconds: 2),
  }) async {
    final result = await _api.write(
      Uint8List.fromList(bytes),
      timeout.inMilliseconds,
    );
    if (!result.ok) {
      throw TransportException(
        result.errorCode ?? 'write_failed',
        result.errorMessage ?? '',
      );
    }
  }

  @override
  Future<TransportChunk> read({
    Duration timeout = const Duration(milliseconds: 150),
  }) async {
    final r = await _api.read(timeout.inMilliseconds);
    if (r.closed) return TransportChunk.closed(r.errorCode ?? 'closed');
    return TransportChunk(r.bytes);
  }
}

class MockReply {
  const MockReply(this.text, {this.delay = Duration.zero});
  final String text;
  final Duration delay;
}

typedef MockResponder = List<MockReply> Function(String command);

class _MockRx {
  _MockRx(this.bytes, this.readyAt) : errorCode = null, closed = false;
  final List<int> bytes;
  final DateTime readyAt;
  final bool closed;
  final String? errorCode;
}

/// In-memory byte transport for tests and explicit demo mode.
/// It is never selected as a hidden production fallback.
class MockObdTransport implements ObdTransport {
  MockObdTransport({
    MockResponder? responder,
    this.bondedDevices = const [
      BondedObdDevice(name: 'OBDII (mock)', address: 'MOCK-OBDII'),
    ],
    this.bluetoothEnabled = true,
    this.chunkSize = 0,
    this.latency = const Duration(milliseconds: 8),
  }) : responder = responder ?? ((_) => const []);

  MockResponder responder;
  List<BondedObdDevice> bondedDevices;
  bool bluetoothEnabled;
  int chunkSize;
  Duration latency;

  final Queue<_MockRx> _rx = Queue();
  final StreamController<void> _wake = StreamController.broadcast();
  String _pending = '';
  bool _connected = false;
  bool _closed = false;
  String? _closedError;

  @override
  Future<bool> isBluetoothEnabled() async => bluetoothEnabled;

  @override
  Future<List<BondedObdDevice>> listBondedDevices() async {
    if (!bluetoothEnabled) throw const TransportException('bluetooth_off');
    return bondedDevices;
  }

  @override
  Future<void> connect(
    String address, {
    Duration timeout = const Duration(seconds: 8),
  }) async {
    if (!bluetoothEnabled) throw const TransportException('bluetooth_off');
    if (!bondedDevices.any((d) => d.address == address)) {
      throw const TransportException('not_bonded');
    }
    _rx.clear();
    _pending = '';
    _closed = false;
    _closedError = null;
    _connected = true;
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
    _closed = true;
    _closedError ??= 'disconnected';
    _wake.add(null);
  }

  @override
  Future<bool> isConnected() async => _connected && !_closed;

  @override
  Future<void> write(
    List<int> bytes, {
    Duration timeout = const Duration(seconds: 2),
  }) async {
    if (!_connected || _closed) throw const TransportException('not_connected');
    for (final b in bytes) {
      if (b == 0x0D || b == 0x0A) {
        final cmd = _pending.trim();
        _pending = '';
        if (cmd.isNotEmpty) _enqueueResponse(cmd);
      } else {
        _pending += String.fromCharCode(b);
      }
    }
  }

  void _enqueueResponse(String command) {
    final replies = responder(command);
    var ready = DateTime.now().add(latency);
    for (final reply in replies) {
      ready = ready.add(reply.delay);
      if (reply.text.isEmpty) continue;
      final data = reply.text.codeUnits;
      if (chunkSize > 0) {
        for (var i = 0; i < data.length; i += chunkSize) {
          final end = i + chunkSize > data.length ? data.length : i + chunkSize;
          _rx.add(_MockRx(data.sublist(i, end), ready));
        }
      } else {
        _rx.add(_MockRx(data, ready));
      }
    }
    _wake.add(null);
  }

  /// Simulates Bluetooth link loss without a local disconnect.
  void simulateRemoteDisconnect([String errorCode = 'remote_closed']) {
    _closed = true;
    _closedError = errorCode;
    _wake.add(null);
  }

  @override
  Future<TransportChunk> read({
    Duration timeout = const Duration(milliseconds: 150),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (true) {
      if (_rx.isNotEmpty) {
        final next = _rx.first;
        final now = DateTime.now();
        if (!next.readyAt.isAfter(now)) {
          _rx.removeFirst();
          if (next.closed) {
            return TransportChunk.closed(next.errorCode ?? 'closed');
          }
          return TransportChunk(next.bytes);
        }
        final wait = next.readyAt.difference(now);
        if (now.add(wait).isAfter(deadline)) {
          await Future<void>.delayed(deadline.difference(now));
          return const TransportChunk([]);
        }
        await _waitOrWake(wait);
        continue;
      }
      if (_closed || !_connected) {
        return TransportChunk.closed(_closedError ?? 'closed');
      }
      final remaining = deadline.difference(DateTime.now());
      if (remaining <= Duration.zero) return const TransportChunk([]);
      await _waitOrWake(remaining);
      if (DateTime.now().isAfter(deadline)) {
        if (_rx.isNotEmpty && !_rx.first.readyAt.isAfter(DateTime.now())) {
          continue;
        }
        return const TransportChunk([]);
      }
    }
  }

  Future<void> _waitOrWake(Duration wait) async {
    final timer = Future<void>.delayed(wait);
    await Future.any<void>([timer, _wake.stream.first]);
  }
}
