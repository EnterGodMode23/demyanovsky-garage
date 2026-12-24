import 'package:permission_handler/permission_handler.dart' as ph;

enum BluetoothPermissionStatus { granted, denied, permanentlyDenied }

/// Runtime access to the Android `BLUETOOTH_CONNECT` permission (API 31+).
/// On older Android versions the platform reports it as granted.
abstract class BluetoothPermission {
  Future<BluetoothPermissionStatus> request();
  Future<void> openAppSettings();
}

class DeviceBluetoothPermission implements BluetoothPermission {
  const DeviceBluetoothPermission();

  @override
  Future<BluetoothPermissionStatus> request() async {
    final result = await ph.Permission.bluetoothConnect.request();
    if (result.isGranted || result.isLimited) {
      return BluetoothPermissionStatus.granted;
    }
    if (result.isPermanentlyDenied) {
      return BluetoothPermissionStatus.permanentlyDenied;
    }
    return BluetoothPermissionStatus.denied;
  }

  @override
  Future<void> openAppSettings() => ph.openAppSettings();
}
