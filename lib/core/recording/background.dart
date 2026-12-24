import 'dart:async';

import 'package:flutter/services.dart';

/// Platform bridge to the Android foreground recording service.
/// The service only keeps the process alive; Dart stays the single writer.
abstract class RecordingBackground {
  Stream<String> get events;

  /// Returns false when the platform did not start the service. Throws
  /// [PlatformException] only for unexpected bridge failures.
  Future<bool> start({bool connectedDevice = false});

  Future<void> stop();
}

class AndroidRecordingBackground implements RecordingBackground {
  AndroidRecordingBackground() {
    _events = _eventChannel
        .receiveBroadcastStream()
        .map((event) {
          if (event is Map) {
            final type = event['type'];
            if (type == 'stop') return 'stop';
            if (type == 'error') {
              return 'error:${event['code'] ?? 'foreground_error'}:${event['message'] ?? ''}';
            }
          }
          return 'event:$event';
        })
        .handleError((Object e) {
          // Stream errors are surfaced as a non-fatal warning event.
          return 'error:event_channel:${e.toString()}';
        });
  }

  static const _methodChannel = MethodChannel(
    'dev.demyanovsky.garage/recording_service',
  );
  static const _eventChannel = EventChannel(
    'dev.demyanovsky.garage/recording_events',
  );
  late final Stream<String> _events;

  @override
  Stream<String> get events => _events;

  @override
  Future<bool> start({bool connectedDevice = false}) async {
    try {
      final result = await _methodChannel.invokeMethod<bool>('start', {
        'connectedDevice': connectedDevice,
      });
      return result ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _methodChannel.invokeMethod<bool>('stop');
    } on MissingPluginException {
      // Non-Android test or unsupported platform: nothing to stop.
    }
  }
}

class FakeRecordingBackground implements RecordingBackground {
  FakeRecordingBackground({this.startResult = true, this.failStart = false});

  bool startResult;
  bool failStart;
  final _events = StreamController<String>.broadcast();
  int startCalls = 0;
  int stopCalls = 0;
  bool lastConnectedDevice = false;

  @override
  Stream<String> get events => _events.stream;

  void emitStopFromNotification() => _events.add('stop');

  @override
  Future<bool> start({bool connectedDevice = false}) async {
    startCalls++;
    lastConnectedDevice = connectedDevice;
    if (failStart) {
      throw PlatformException(code: 'start_failed', message: 'test failure');
    }
    return startResult;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }

  Future<void> dispose() => _events.close();
}
