import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/database/app_database.dart';

class VehicleDraft {
  const VehicleDraft({
    required this.name,
    required this.make,
    required this.model,
    required this.year,
    required this.engine,
    required this.transmission,
    required this.drivetrain,
    this.vin,
    this.notes,
  });

  final String name;
  final String make;
  final String model;
  final int year;
  final String engine;
  final String transmission;
  final String drivetrain;
  final String? vin;
  final String? notes;
}

class GarageState {
  const GarageState({
    this.loading = true,
    this.vehicles = const [],
    this.vehicle,
    this.odometer,
    this.components = const [],
    this.error,
  });

  final bool loading;
  final List<Vehicle> vehicles;
  final Vehicle? vehicle;
  final OdometerRecord? odometer;
  final List<VehicleComponent> components;
  final String? error;

  bool get hasVehicle => vehicle != null;
}

class GarageCubit extends Cubit<GarageState> {
  GarageCubit(this.db) : super(const GarageState()) {
    _vehiclesSub = db.watchVehicles().listen(
      _onVehicles,
      onError: (Object e) => _setError(e),
    );
    _settingsSub = db.watchSettings().listen(
      _onSettings,
      onError: (Object e) => _setError(e),
    );
  }

  final AppDatabase db;
  StreamSubscription<List<Vehicle>>? _vehiclesSub;
  StreamSubscription<Map<String, String>>? _settingsSub;
  StreamSubscription<OdometerRecord?>? _odometerSub;
  StreamSubscription<List<VehicleComponent>>? _componentsSub;

  List<Vehicle> _vehicles = [];
  int? _selectedId;
  int? _boundId;
  OdometerRecord? _odometer;
  List<VehicleComponent> _components = [];

  void _onVehicles(List<Vehicle> vehicles) {
    _vehicles = vehicles;
    _resolve();
  }

  void _onSettings(Map<String, String> settings) {
    _selectedId = int.tryParse(settings['selected_vehicle_id'] ?? '');
    _resolve();
  }

  void _resolve() {
    Vehicle? desired;
    if (_vehicles.isNotEmpty) {
      desired =
          _vehicles.where((v) => v.id == _selectedId).firstOrNull ??
          _vehicles.first;
    }
    if (desired == null) {
      _unbind();
      _odometer = null;
      _components = [];
      emit(
        GarageState(loading: false, vehicles: _vehicles, error: state.error),
      );
      return;
    }
    if (_boundId != desired.id) {
      _bind(desired.id);
    }
    emit(
      GarageState(
        loading: false,
        vehicles: _vehicles,
        vehicle: desired,
        odometer: _odometer,
        components: _components,
        error: state.error,
      ),
    );
  }

  void _bind(int vehicleId) {
    _unbind();
    _boundId = vehicleId;
    _odometer = null;
    _components = [];
    _odometerSub = db.watchLatestOdometer(vehicleId).listen((record) {
      if (_boundId != vehicleId) return;
      _odometer = record;
      _emitCurrent();
    }, onError: (Object e) => _setError(e));
    _componentsSub = db.watchComponents(vehicleId).listen((items) {
      if (_boundId != vehicleId) return;
      _components = items;
      _emitCurrent();
    }, onError: (Object e) => _setError(e));
  }

  void _unbind() {
    _odometerSub?.cancel();
    _odometerSub = null;
    _componentsSub?.cancel();
    _componentsSub = null;
    _boundId = null;
  }

  void _emitCurrent() {
    final selected =
        _vehicles.where((v) => v.id == _selectedId).firstOrNull ??
        _vehicles.firstOrNull;
    final vehicle =
        _vehicles.where((v) => v.id == _boundId).firstOrNull ?? selected;
    emit(
      GarageState(
        loading: false,
        vehicles: _vehicles,
        vehicle: vehicle,
        odometer: _odometer,
        components: _components,
        error: state.error,
      ),
    );
  }

  void _setError(Object error) {
    if (isClosed) return;
    emit(
      GarageState(
        loading: false,
        vehicles: _vehicles,
        vehicle: state.vehicle,
        odometer: _odometer,
        components: _components,
        error: _describe(error),
      ),
    );
  }

  String _describe(Object error) =>
      error is Exception ? error.toString() : 'Ошибка локальной базы данных';

  Future<void> selectVehicle(int id) =>
      db.setSetting('selected_vehicle_id', '$id');

  Future<int?> saveVehicle(VehicleDraft draft, {int? id}) async {
    try {
      final now = DateTime.now().toUtc().millisecondsSinceEpoch;
      int vehicleId;
      if (id == null) {
        vehicleId = await db.insertVehicle(
          VehiclesCompanion.insert(
            name: draft.name.trim(),
            make: draft.make.trim(),
            model: draft.model.trim(),
            year: draft.year,
            vin: Value(_nullable(draft.vin)),
            engine: draft.engine.trim(),
            transmission: draft.transmission.trim(),
            drivetrain: draft.drivetrain.trim(),
            notes: Value(_nullable(draft.notes)),
            createdAtUtcMs: now,
          ),
        );
      } else {
        vehicleId = id;
        await db.updateVehicle(
          id,
          VehiclesCompanion(
            name: Value(draft.name.trim()),
            make: Value(draft.make.trim()),
            model: Value(draft.model.trim()),
            year: Value(draft.year),
            vin: Value(_nullable(draft.vin)),
            engine: Value(draft.engine.trim()),
            transmission: Value(draft.transmission.trim()),
            drivetrain: Value(draft.drivetrain.trim()),
            notes: Value(_nullable(draft.notes)),
          ),
        );
      }
      await db.setSetting('selected_vehicle_id', '$vehicleId');
      return vehicleId;
    } catch (e) {
      _setError(e);
      return null;
    }
  }

  Future<bool> addOdometer({
    required int vehicleId,
    required int odometerKm,
    required int recordedAtUtcMs,
    String? note,
  }) async {
    try {
      await db.insertOdometer(
        OdometerRecordsCompanion.insert(
          vehicleId: vehicleId,
          odometerKm: odometerKm,
          recordedAtUtcMs: recordedAtUtcMs,
          source: 'manual',
          note: Value(_nullable(note)),
        ),
      );
      return true;
    } catch (e) {
      _setError(e);
      return false;
    }
  }

  Future<bool> addComponent({
    required int vehicleId,
    required String kind,
    required String name,
    String? details,
    int? installedAtUtcMs,
    int? installedOdometerKm,
    int? costMinor,
    String? note,
  }) async {
    try {
      await db.insertComponent(
        VehicleComponentsCompanion.insert(
          vehicleId: vehicleId,
          kind: kind.trim(),
          name: name.trim(),
          details: Value(_nullable(details)),
          installedAtUtcMs: Value(installedAtUtcMs),
          installedOdometerKm: Value(installedOdometerKm),
          costMinor: Value(costMinor),
          note: Value(_nullable(note)),
          createdAtUtcMs: DateTime.now().toUtc().millisecondsSinceEpoch,
        ),
      );
      return true;
    } catch (e) {
      _setError(e);
      return false;
    }
  }

  String? _nullable(String? value) {
    final v = value?.trim();
    return v == null || v.isEmpty ? null : v;
  }

  @override
  Future<void> close() async {
    await _vehiclesSub?.cancel();
    await _settingsSub?.cancel();
    await _odometerSub?.cancel();
    await _componentsSub?.cancel();
    return super.close();
  }
}
