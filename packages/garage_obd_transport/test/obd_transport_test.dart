import 'package:flutter_test/flutter_test.dart';
import 'package:garage_obd_transport/garage_obd_transport.dart';

void main() {
  test('mock transport fragments bytes and assembles responses', () async {
    final t = MockObdTransport(
      chunkSize: 2,
      latency: Duration.zero,
      responder: (cmd) => cmd == '010C' ? const [MockReply('41 0C 0B B8\r\r>')] : const [],
    );
    await t.connect('MOCK-OBDII');
    await t.write('010C\r'.codeUnits);
    var text = '';
    for (var i = 0; i < 20 && !text.endsWith('>'); i++) {
      final chunk = await t.read(timeout: const Duration(milliseconds: 30));
      text += String.fromCharCodes(chunk.bytes);
    }
    expect(text, '41 0C 0B B8\r\r>');
  });

  test('mock transport timeout, disconnect and remote loss', () async {
    final t = MockObdTransport(latency: Duration.zero);
    await t.connect('MOCK-OBDII');
    await t.write('0100\r'.codeUnits);
    final timeout = await t.read(timeout: const Duration(milliseconds: 15));
    expect(timeout.isTimeout, true);
    t.simulateRemoteDisconnect();
    final closed = await t.read(timeout: const Duration(milliseconds: 30));
    expect(closed.closed, true);
    expect(closed.errorCode, 'remote_closed');
  });

  test('mock transport rejects missing device and bluetooth off', () async {
    final t = MockObdTransport(bluetoothEnabled: false);
    expect(() => t.connect('MOCK-OBDII'), throwsA(isA<TransportException>()));
    await expectLater(t.listBondedDevices(), throwsA(isA<TransportException>()));
  });
}
