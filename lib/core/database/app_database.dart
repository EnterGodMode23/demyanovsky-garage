import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

part 'app_database.g.dart';

class Vehicles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get make => text()();
  TextColumn get model => text()();
  IntColumn get year => integer()();
  TextColumn get vin => text().nullable()();
  TextColumn get engine => text()();
  TextColumn get transmission => text()();
  TextColumn get drivetrain => text()();
  TextColumn get notes => text().nullable()();
  IntColumn get createdAtUtcMs => integer()();
}

class VehicleComponents extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vehicleId => integer().references(Vehicles, #id)();
  TextColumn get kind => text()();
  TextColumn get name => text()();
  TextColumn get details => text().nullable()();
  IntColumn get installedAtUtcMs => integer().nullable()();
  IntColumn get installedOdometerKm => integer().nullable()();
  IntColumn get costMinor => integer().nullable()();
  TextColumn get note => text().nullable()();
  IntColumn get createdAtUtcMs => integer()();
}

class OdometerRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vehicleId => integer().references(Vehicles, #id)();
  IntColumn get odometerKm => integer()();
  IntColumn get recordedAtUtcMs => integer()();
  TextColumn get source => text()();
  TextColumn get note => text().nullable()();
}

class AdapterProfiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vehicleId => integer().references(Vehicles, #id)();
  TextColumn get name => text()();
  TextColumn get address => text()();
  TextColumn get protocolHint => text().nullable()();
  IntColumn get createdAtUtcMs => integer()();
}

class ConnectionSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vehicleId => integer().references(Vehicles, #id)();
  IntColumn get adapterProfileId => integer().nullable()();
  IntColumn get startedAtUtcMs => integer()();
  IntColumn get endedAtUtcMs => integer().nullable()();
  TextColumn get status => text()();
  TextColumn get protocol => text().nullable()();
  TextColumn get adapterVersion => text().nullable()();
  TextColumn get error => text().nullable()();
  BoolColumn get demo => boolean().withDefault(const Constant(false))();
}

@TableIndex(name: 'idx_trips_vehicle', columns: {#vehicleId, #startedAtUtcMs})
class Trips extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vehicleId => integer().references(Vehicles, #id)();
  IntColumn get startedAtUtcMs => integer()();
  IntColumn get endedAtUtcMs => integer().nullable()();
  IntColumn get startMonoUs => integer().nullable()();
  TextColumn get status => text()(); // recording, completed, interrupted
  RealColumn get distanceM => real().withDefault(const Constant(0))();
  IntColumn get movingMs => integer().withDefault(const Constant(0))();
  IntColumn get stoppedMs => integer().withDefault(const Constant(0))();
  RealColumn get avgSpeedKmh => real().withDefault(const Constant(0))();
  RealColumn get movingAvgSpeedKmh => real().withDefault(const Constant(0))();
  RealColumn get maxGpsSpeedKmh => real().withDefault(const Constant(0))();
  RealColumn get maxObdSpeedKmh => real().withDefault(const Constant(0))();
  IntColumn get gapCount => integer().withDefault(const Constant(0))();
  IntColumn get locationCount => integer().withDefault(const Constant(0))();
  IntColumn get motionBatchCount => integer().withDefault(const Constant(0))();
  IntColumn get obdSampleCount => integer().withDefault(const Constant(0))();
  BoolColumn get hasGps => boolean().withDefault(const Constant(false))();
  BoolColumn get hasImu => boolean().withDefault(const Constant(false))();
  BoolColumn get hasObd => boolean().withDefault(const Constant(false))();
  BoolColumn get demo => boolean().withDefault(const Constant(false))();
  TextColumn get error => text().nullable()();
  IntColumn get updatedAtUtcMs => integer()();
}

@TableIndex(name: 'idx_location_trip_ts', columns: {#tripId, #tsUtcMs})
class LocationSamples extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get tripId => integer().references(Trips, #id)();
  IntColumn get tsUtcMs => integer()();
  IntColumn get monoUs => integer()();
  RealColumn get lat => real()();
  RealColumn get lon => real()();
  RealColumn get accuracyM => real()();
  RealColumn get altitudeM => real().nullable()();
  RealColumn get altitudeAccuracyM => real().nullable()();
  RealColumn get speedMps => real().nullable()();
  RealColumn get speedAccuracyMps => real().nullable()();
  BoolColumn get speedFromGps => boolean().withDefault(const Constant(false))();
  RealColumn get headingDeg => real().nullable()();
  BoolColumn get accepted => boolean()();
  TextColumn get rejectReason => text().nullable()();
  RealColumn get distanceDeltaM => real().withDefault(const Constant(0))();
  IntColumn get segment => integer().withDefault(const Constant(0))();
  TextColumn get source => text()();
  BoolColumn get demo => boolean().withDefault(const Constant(false))();
}

@TableIndex(name: 'idx_motion_trip_ts', columns: {#tripId, #startUtcMs})
class MotionBatches extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get tripId => integer().references(Trips, #id)();
  IntColumn get startUtcMs => integer()();
  IntColumn get startMonoUs => integer()();
  IntColumn get durationMs => integer()();
  IntColumn get frameCount => integer()();
  IntColumn get nominalHz => integer()();
  BlobColumn get packedData => blob()();
  BoolColumn get hasAccel => boolean().withDefault(const Constant(false))();
  BoolColumn get hasLinear => boolean().withDefault(const Constant(false))();
  BoolColumn get hasGyro => boolean().withDefault(const Constant(false))();
  BoolColumn get hasPressure => boolean().withDefault(const Constant(false))();
  BoolColumn get calibrated => boolean().withDefault(const Constant(false))();
  RealColumn get calibrationQuality => real().nullable()();
  RealColumn get maxLongitudinalG => real().nullable()();
  RealColumn get minLongitudinalG => real().nullable()();
  RealColumn get maxLateralAbsG => real().nullable()();
  RealColumn get maxMagnitudeG => real().nullable()();
  TextColumn get source => text()();
  BoolColumn get demo => boolean().withDefault(const Constant(false))();
}

@TableIndex(name: 'idx_obd_trip_ts', columns: {#tripId, #tsUtcMs})
class ObdSamples extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get tripId => integer().references(Trips, #id)();
  IntColumn get tsUtcMs => integer()();
  IntColumn get monoUs => integer()();
  TextColumn get pid => text()();
  TextColumn get name => text()();
  RealColumn get value => real()();
  TextColumn get unit => text()();
  TextColumn get quality => text()();
  TextColumn get source => text()();
  TextColumn get rawHex => text().nullable()();
  BoolColumn get demo => boolean().withDefault(const Constant(false))();
}

@TableIndex(name: 'idx_diagnostic_vehicle_ts', columns: {#vehicleId, #tsUtcMs})
class DiagnosticEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vehicleId => integer().references(Vehicles, #id)();
  IntColumn get tripId => integer().nullable()();
  TextColumn get kind => text()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  TextColumn get severity => text()();
  TextColumn get code => text().nullable()();
  TextColumn get source => text()();
  TextColumn get snapshotJson => text().nullable()();
  BoolColumn get demo => boolean().withDefault(const Constant(false))();
  IntColumn get tsUtcMs => integer()();
}

@TableIndex(
  name: 'idx_parking_vehicle_ts',
  columns: {#vehicleId, #capturedAtUtcMs},
)
class ParkingLocations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vehicleId => integer().references(Vehicles, #id)();
  RealColumn get lat => real()();
  RealColumn get lon => real()();
  RealColumn get accuracyM => real()();
  IntColumn get capturedAtUtcMs => integer()();
  TextColumn get source => text()();
  TextColumn get note => text().nullable()();
  BoolColumn get demo => boolean().withDefault(const Constant(false))();
  IntColumn get createdAtUtcMs => integer()();
}

class Attachments extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get ownerType => text()();
  IntColumn get ownerId => integer()();
  TextColumn get kind => text()();
  TextColumn get filePath => text()();
  TextColumn get mimeType => text().nullable()();
  IntColumn get createdAtUtcMs => integer()();
}

class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    Vehicles,
    VehicleComponents,
    OdometerRecords,
    AdapterProfiles,
    ConnectionSessions,
    Trips,
    LocationSamples,
    MotionBatches,
    ObdSamples,
    DiagnosticEvents,
    ParkingLocations,
    Attachments,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final docs = await getApplicationDocumentsDirectory();
      final temp = await getTemporaryDirectory();
      sqlite3.tempDirectory = temp.path;
      final file = File(p.join(docs.path, 'garage.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }

  // Vehicles & profile
  Stream<List<Vehicle>> watchVehicles() =>
      (select(vehicles)..orderBy([(t) => OrderingTerm.asc(t.id)])).watch();

  Stream<Vehicle?> watchVehicle(int id) =>
      (select(vehicles)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<Vehicle?> vehicle(int id) =>
      (select(vehicles)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertVehicle(VehiclesCompanion entry) =>
      into(vehicles).insert(entry);

  Future<void> updateVehicle(int id, VehiclesCompanion entry) =>
      (update(vehicles)..where((t) => t.id.equals(id))).write(entry);

  Future<void> deleteVehicle(int id) =>
      (delete(vehicles)..where((t) => t.id.equals(id))).go();

  Stream<List<VehicleComponent>> watchComponents(int vehicleId) =>
      (select(vehicleComponents)
            ..where((t) => t.vehicleId.equals(vehicleId))
            ..orderBy([
              (t) => OrderingTerm.desc(t.installedAtUtcMs),
              (t) => OrderingTerm.desc(t.id),
            ]))
          .watch();

  Future<int> insertComponent(VehicleComponentsCompanion entry) =>
      into(vehicleComponents).insert(entry);

  Stream<OdometerRecord?> watchLatestOdometer(int vehicleId) =>
      (select(odometerRecords)
            ..where((t) => t.vehicleId.equals(vehicleId))
            ..orderBy([
              (t) => OrderingTerm.desc(t.recordedAtUtcMs),
              (t) => OrderingTerm.desc(t.id),
            ])
            ..limit(1))
          .watchSingleOrNull();

  Future<int> insertOdometer(OdometerRecordsCompanion entry) =>
      into(odometerRecords).insert(entry);

  Stream<List<AdapterProfile>> watchAdapters(int vehicleId) =>
      (select(adapterProfiles)
            ..where((t) => t.vehicleId.equals(vehicleId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAtUtcMs)]))
          .watch();

  Future<AdapterProfile?> adapter(int id) => (select(
    adapterProfiles,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertAdapter(AdapterProfilesCompanion entry) =>
      into(adapterProfiles).insert(entry);

  Future<void> deleteAdapter(int id) =>
      (delete(adapterProfiles)..where((t) => t.id.equals(id))).go();

  Future<int> insertConnectionSession(ConnectionSessionsCompanion entry) =>
      into(connectionSessions).insert(entry);

  Future<void> updateConnectionSession(
    int id,
    ConnectionSessionsCompanion entry,
  ) => (update(connectionSessions)..where((t) => t.id.equals(id))).write(entry);

  // Trips
  Stream<List<Trip>> watchTrips(int vehicleId) =>
      (select(trips)
            ..where((t) => t.vehicleId.equals(vehicleId))
            ..orderBy([(t) => OrderingTerm.desc(t.startedAtUtcMs)]))
          .watch();

  Stream<Trip?> watchLatestTrip(int vehicleId) =>
      (select(trips)
            ..where((t) => t.vehicleId.equals(vehicleId))
            ..orderBy([(t) => OrderingTerm.desc(t.startedAtUtcMs)])
            ..limit(1))
          .watchSingleOrNull();

  Stream<Trip?> watchTrip(int id) =>
      (select(trips)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<Trip?> trip(int id) =>
      (select(trips)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<Trip>> recordingTrips() =>
      (select(trips)..where((t) => t.status.equals('recording'))).get();

  Future<int> insertTrip(TripsCompanion entry) => into(trips).insert(entry);

  Future<void> updateTrip(int id, TripsCompanion entry) =>
      (update(trips)..where((t) => t.id.equals(id))).write(entry);

  Future<void> insertLocationBatch(
    List<LocationSamplesCompanion> entries,
  ) async {
    if (entries.isEmpty) return;
    await batch((b) => b.insertAll(locationSamples, entries));
  }

  Future<void> insertMotionBatch(MotionBatchesCompanion entry) =>
      into(motionBatches).insert(entry);

  Future<void> insertObdBatch(List<ObdSamplesCompanion> entries) async {
    if (entries.isEmpty) return;
    await batch((b) => b.insertAll(obdSamples, entries));
  }

  Stream<List<LocationSample>> watchLocationSamples(int tripId) =>
      (select(locationSamples)
            ..where((t) => t.tripId.equals(tripId))
            ..orderBy([
              (t) => OrderingTerm.asc(t.tsUtcMs),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .watch();

  Future<List<LocationSample>> locationSamplesFor(int tripId) =>
      (select(locationSamples)
            ..where((t) => t.tripId.equals(tripId))
            ..orderBy([
              (t) => OrderingTerm.asc(t.tsUtcMs),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .get();

  Stream<List<MotionBatche>> watchMotionBatches(int tripId) =>
      (select(motionBatches)
            ..where((t) => t.tripId.equals(tripId))
            ..orderBy([(t) => OrderingTerm.asc(t.startUtcMs)]))
          .watch();

  Future<List<MotionBatche>> motionBatchesFor(int tripId) =>
      (select(motionBatches)
            ..where((t) => t.tripId.equals(tripId))
            ..orderBy([(t) => OrderingTerm.asc(t.startUtcMs)]))
          .get();

  Stream<List<ObdSample>> watchObdSamples(int tripId) =>
      (select(obdSamples)
            ..where((t) => t.tripId.equals(tripId))
            ..orderBy([
              (t) => OrderingTerm.asc(t.tsUtcMs),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .watch();

  Future<List<ObdSample>> obdSamplesFor(int tripId) =>
      (select(obdSamples)
            ..where((t) => t.tripId.equals(tripId))
            ..orderBy([
              (t) => OrderingTerm.asc(t.tsUtcMs),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .get();

  /// Latest stored reading per PID, useful on Home as "last known values".
  Stream<List<ObdSample>> watchLatestObdReadings() {
    return customSelect(
      'SELECT s.* FROM obd_samples s '
      'INNER JOIN (SELECT pid, MAX(id) AS max_id FROM obd_samples GROUP BY pid) m ON s.id = m.max_id',
      readsFrom: {obdSamples},
    ).watch().map((rows) => rows.map((r) => obdSamples.map(r.data)).toList());
  }

  // Diagnostics
  Stream<List<DiagnosticEvent>> watchDiagnosticEvents(
    int vehicleId, {
    int limit = 20,
  }) =>
      (select(diagnosticEvents)
            ..where((t) => t.vehicleId.equals(vehicleId))
            ..orderBy([
              (t) => OrderingTerm.desc(t.tsUtcMs),
              (t) => OrderingTerm.desc(t.id),
            ])
            ..limit(limit))
          .watch();

  Future<int> insertDiagnosticEvent(DiagnosticEventsCompanion entry) =>
      into(diagnosticEvents).insert(entry);

  Future<void> deleteDiagnosticEvent(int id) =>
      (delete(diagnosticEvents)..where((t) => t.id.equals(id))).go();

  // Parking
  Stream<List<ParkingLocation>> watchParking(int vehicleId) =>
      (select(parkingLocations)
            ..where((t) => t.vehicleId.equals(vehicleId))
            ..orderBy([(t) => OrderingTerm.desc(t.capturedAtUtcMs)]))
          .watch();

  Future<ParkingLocation?> parking(int id) => (select(
    parkingLocations,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertParking(ParkingLocationsCompanion entry) =>
      into(parkingLocations).insert(entry);

  Future<void> updateParking(int id, ParkingLocationsCompanion entry) =>
      (update(parkingLocations)..where((t) => t.id.equals(id))).write(entry);

  // Attachments
  Future<int> insertAttachment(AttachmentsCompanion entry) =>
      into(attachments).insert(entry);

  Future<Attachment?> latestAttachment(
    String ownerType,
    int ownerId,
    String kind,
  ) =>
      (select(attachments)
            ..where(
              (t) =>
                  t.ownerType.equals(ownerType) &
                  t.ownerId.equals(ownerId) &
                  t.kind.equals(kind),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.id)])
            ..limit(1))
          .getSingleOrNull();

  Stream<Attachment?> watchLatestAttachment(
    String ownerType,
    int ownerId,
    String kind,
  ) =>
      (select(attachments)
            ..where(
              (t) =>
                  t.ownerType.equals(ownerType) &
                  t.ownerId.equals(ownerId) &
                  t.kind.equals(kind),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.id)])
            ..limit(1))
          .watchSingleOrNull();

  // Settings
  Stream<Map<String, String>> watchSettings() =>
      select(appSettings)
          .watch()
          .map((rows) => {for (final row in rows) row.key: row.value});

  Future<String?> getSetting(String key) async {
    final row = await (select(
      appSettings,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> setSetting(String key, String? value) async {
    if (value == null) {
      await (delete(appSettings)..where((t) => t.key.equals(key))).go();
    } else {
      await into(appSettings)
          .insertOnConflictUpdate(AppSetting(key: key, value: value));
    }
  }

  // Maintenance of local data
  Future<void> wipeUserData() async {
    await transaction(() async {
      await delete(attachments).go();
      await delete(parkingLocations).go();
      await delete(diagnosticEvents).go();
      await delete(obdSamples).go();
      await delete(motionBatches).go();
      await delete(locationSamples).go();
      await delete(trips).go();
      await delete(connectionSessions).go();
      await delete(adapterProfiles).go();
      await delete(odometerRecords).go();
      await delete(vehicleComponents).go();
      await delete(vehicles).go();
      await delete(appSettings).go();
    });
  }

  Future<void> vacuumTo(File target) async {
    if (await target.exists()) await target.delete();
    final escaped = target.path.replaceAll("'", "''");
    await customStatement("VACUUM INTO '$escaped'");
  }

  /// Creates the single primary profile from the owner's initial data when the DB is empty.
  Future<int?> ensureInitialProfile() async {
    final existing = await select(vehicles).get();
    if (existing.isNotEmpty) {
      await setSetting('profile_seeded', '1');
      final selected = await getSetting('selected_vehicle_id');
      if (selected != null) return int.tryParse(selected) ?? existing.first.id;
      await setSetting('selected_vehicle_id', existing.first.id.toString());
      return existing.first.id;
    }
    // The owner's initial profile is seeded only once per fresh installation.
    if (await getSetting('profile_seeded') == '1') return null;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final vehicleId = await insertVehicle(
      VehiclesCompanion.insert(
        name: 'BMW 325i E90',
        make: 'BMW',
        model: '325i E90',
        year: 2005,
        engine: 'N52B25, 2.5 л, R6',
        transmission: 'ZF АКПП (модель не подтверждена)',
        drivetrain: 'Задний привод',
        notes: const Value(
          'Катализаторы и DISA удалены, индикация Check Engine отключена программно (со слов владельца).',
        ),
        createdAtUtcMs: now,
      ),
    );
    await insertOdometer(
      OdometerRecordsCompanion.insert(
        vehicleId: vehicleId,
        odometerKm: 443563,
        recordedAtUtcMs: DateTime.utc(2026, 12, 19).millisecondsSinceEpoch,
        source: 'initial_profile',
        note: const Value('Последний известный пробег кузова'),
      ),
    );
    await insertComponent(
      VehicleComponentsCompanion.insert(
        vehicleId: vehicleId,
        kind: 'engine',
        name: 'N52B25AF (донор E60)',
        installedAtUtcMs: Value(
          DateTime.utc(2024, 5, 22).millisecondsSinceEpoch,
        ),
        installedOdometerKm: const Value(149980),
        costMinor: const Value(13741400),
        note: const Value(
          'Заявленный пробег двигателя при установке 149 980 км (не пробег кузова); стоимость 137 414 ₽.',
        ),
        createdAtUtcMs: now,
      ),
    );
    await insertComponent(
      VehicleComponentsCompanion.insert(
        vehicleId: vehicleId,
        kind: 'engine_history',
        name: 'N52B25AF — предыдущая замена',
        installedAtUtcMs: Value(
          DateTime.utc(2021, 9, 8).millisecondsSinceEpoch,
        ),
        installedOdometerKm: const Value(335213),
        note: const Value('Пробег кузова на дату замены.'),
        createdAtUtcMs: now,
      ),
    );
    await setSetting('selected_vehicle_id', vehicleId.toString());
    await setSetting('profile_seeded', '1');
    return vehicleId;
  }

  Future<AdapterProfile?> findAdapter(int vehicleId, String address) =>
      (select(adapterProfiles)
            ..where(
              (t) => t.vehicleId.equals(vehicleId) & t.address.equals(address),
            )
            ..limit(1))
          .getSingleOrNull();

  Future<void> updateAdapterName(int id, String name) =>
      (update(adapterProfiles)..where((t) => t.id.equals(id))).write(
        AdapterProfilesCompanion(name: Value(name)),
      );

  Future<void> updateParkingNote(int id, String? note) =>
      (update(parkingLocations)..where((t) => t.id.equals(id))).write(
        ParkingLocationsCompanion(note: Value(note)),
      );

  Future<void> wipeUserDataKeepingSeedFlag() async {
    await wipeUserData();
    await setSetting('profile_seeded', '1');
  }

  Future<void> setParkingPhoto(
    int parkingId,
    String filePath, {
    String? mimeType,
  }) async {
    await insertAttachment(
      AttachmentsCompanion.insert(
        ownerType: 'parking',
        ownerId: parkingId,
        kind: 'photo',
        filePath: filePath,
        mimeType: Value(mimeType),
        createdAtUtcMs: DateTime.now().toUtc().millisecondsSinceEpoch,
      ),
    );
  }
}
