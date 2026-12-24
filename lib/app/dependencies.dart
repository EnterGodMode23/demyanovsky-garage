import '../core/clock.dart';
import '../core/database/app_database.dart';
import '../core/location/location.dart';
import '../core/motion/motion.dart';
import '../core/motion/motion_service.dart';
import '../core/obd/bluetooth_permission.dart';
import '../core/recording/background.dart';
import '../core/recording/export_service.dart';
import '../core/recording/recording_service.dart';
import '../features/connection/obd_connection_bloc.dart';

/// Long-lived application services created once at process start.
class AppDependencies {
  AppDependencies({
    required this.clock,
    required this.db,
    required this.location,
    required this.motion,
    required this.background,
    required this.recording,
    required this.exports,
    this.bluetoothPermission = const DeviceBluetoothPermission(),
    this.obdTransportFactory,
  });

  final AppClock clock;
  final AppDatabase db;
  final LocationSource location;
  final MotionSource motion;
  final RecordingBackground background;
  final RecordingService recording;
  final ExportService exports;
  final BluetoothPermission bluetoothPermission;
  final ObdTransportFactory? obdTransportFactory;

  static Future<AppDependencies> bootstrap() async {
    final clock = AppClock();
    final db = AppDatabase();
    await db.ensureInitialProfile();
    final location = DeviceLocationSource(clock: clock);
    final motion = DeviceMotionSource(clock: clock);
    final background = AndroidRecordingBackground();
    final recording = RecordingService(
      db: db,
      clock: clock,
      location: location,
      motion: motion,
      background: background,
    );
    await recording.initialize();
    return AppDependencies(
      clock: clock,
      db: db,
      location: location,
      motion: motion,
      background: background,
      recording: recording,
      exports: ExportService(),
    );
  }
}
