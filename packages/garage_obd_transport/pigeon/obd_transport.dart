import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'garage_obd_transport',
    dartOut: 'lib/src/obd_host_api.g.dart',
    kotlinOut:
        'android/src/main/kotlin/dev/demyanovsky/garage_obd_transport/ObdHostApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'dev.demyanovsky.garage_obd_transport'),
  ),
)
class BondedDevice {
  BondedDevice({required this.name, required this.address});

  String name;
  String address;
}

class DeviceListResult {
  DeviceListResult({required this.devices, this.errorCode, this.errorMessage});

  List<BondedDevice> devices;
  String? errorCode;
  String? errorMessage;
}

class HostResult {
  HostResult({required this.ok, this.errorCode, this.errorMessage});

  bool ok;
  String? errorCode;
  String? errorMessage;
}

class ReadResult {
  ReadResult({required this.bytes, required this.closed, this.errorCode});

  Uint8List bytes;
  bool closed;
  String? errorCode;
}

@HostApi()
abstract class ObdHostApi {
  @async
  bool isBluetoothEnabled();

  @async
  DeviceListResult listBondedDevices();

  @async
  HostResult connect(String address, String uuid, int timeoutMs);

  @async
  void disconnect();

  @async
  bool isConnected();

  @async
  HostResult write(Uint8List data, int timeoutMs);

  /// Waits up to [timeoutMs] for one chunk from the background reader.
  /// Never blocks longer than the timeout so that disconnect/cancel can run.
  @async
  ReadResult read(int timeoutMs);
}
