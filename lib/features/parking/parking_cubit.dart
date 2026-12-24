import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/clock.dart';
import '../../core/database/app_database.dart';
import '../../core/location/location.dart';

enum ParkingCaptureStatus {
  idle,
  loading,
  needsLowAccuracyConfirm,
  saved,
  error,
}

class ParkingState {
  const ParkingState({
    this.status = ParkingCaptureStatus.idle,
    this.errorMessage,
    this.pendingFix,
    this.savedParkingId,
    this.distanceM,
    this.distanceAccuracyM,
    this.distanceLoading = false,
    this.distanceError,
  });

  final ParkingCaptureStatus status;
  final String? errorMessage;
  final LocationFix? pendingFix;
  final int? savedParkingId;
  final double? distanceM;
  final double? distanceAccuracyM;
  final bool distanceLoading;
  final String? distanceError;

  ParkingState copyWith({
    ParkingCaptureStatus? status,
    String? errorMessage,
    LocationFix? pendingFix,
    int? savedParkingId,
    double? distanceM,
    double? distanceAccuracyM,
    bool? distanceLoading,
    String? distanceError,
    bool clearError = false,
    bool clearPending = false,
    bool clearDistance = false,
  }) => ParkingState(
    status: status ?? this.status,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    pendingFix: clearPending ? null : pendingFix ?? this.pendingFix,
    savedParkingId: savedParkingId ?? this.savedParkingId,
    distanceM: clearDistance ? null : distanceM ?? this.distanceM,
    distanceAccuracyM: clearDistance
        ? null
        : distanceAccuracyM ?? this.distanceAccuracyM,
    distanceLoading: distanceLoading ?? this.distanceLoading,
    distanceError: clearDistance ? null : distanceError ?? this.distanceError,
  );
}

/// Manual parking capture and the explicit on-demand distance check.
class ParkingCubit extends Cubit<ParkingState> {
  ParkingCubit({required this.db, required this.location, required this.clock})
    : super(const ParkingState());

  final AppDatabase db;
  final LocationSource location;
  final AppClock clock;

  /// Above this horizontal accuracy the user must consciously confirm saving.
  static const double lowAccuracyThresholdM = 50;

  bool get _busy =>
      state.status == ParkingCaptureStatus.loading || state.distanceLoading;

  Future<void> captureCurrent({
    required int vehicleId,
    required bool demo,
  }) async {
    if (state.status == ParkingCaptureStatus.loading) return;
    emit(
      state.copyWith(
        status: ParkingCaptureStatus.loading,
        clearError: true,
        clearPending: true,
        clearDistance: true,
      ),
    );
    try {
      final fix = await location.current(demo: demo);
      if (!fix.lat.isFinite || !fix.lon.isFinite || fix.accuracyM <= 0) {
        emit(
          state.copyWith(
            status: ParkingCaptureStatus.error,
            errorMessage: 'Получена некорректная координата. Попробуйте измерить ещё раз.',
          ),
        );
        return;
      }
      if (!demo && fix.accuracyM > lowAccuracyThresholdM) {
        emit(
          state.copyWith(
            status: ParkingCaptureStatus.needsLowAccuracyConfirm,
            pendingFix: fix,
          ),
        );
        return;
      }
      await _saveFix(vehicleId: vehicleId, fix: fix);
    } on LocationException catch (e) {
      emit(
        state.copyWith(
          status: ParkingCaptureStatus.error,
          errorMessage: e.message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ParkingCaptureStatus.error,
          errorMessage: 'Не удалось получить координаты: $e',
        ),
      );
    }
  }

  Future<void> confirmLowAccuracy({required int vehicleId}) async {
    final fix = state.pendingFix;
    if (fix == null ||
        state.status != ParkingCaptureStatus.needsLowAccuracyConfirm) {
      return;
    }
    emit(state.copyWith(status: ParkingCaptureStatus.loading));
    try {
      await _saveFix(vehicleId: vehicleId, fix: fix);
    } catch (e) {
      emit(
        state.copyWith(
          status: ParkingCaptureStatus.error,
          errorMessage: 'Не удалось сохранить парковку: $e',
        ),
      );
    }
  }

  void cancelLowAccuracy() {
    if (state.status != ParkingCaptureStatus.needsLowAccuracyConfirm) return;
    emit(state.copyWith(status: ParkingCaptureStatus.idle, clearPending: true));
  }

  Future<void> _saveFix({
    required int vehicleId,
    required LocationFix fix,
  }) async {
    final now = clock.nowUtcMs();
    final id = await db.insertParking(
      ParkingLocationsCompanion.insert(
        vehicleId: vehicleId,
        lat: fix.lat,
        lon: fix.lon,
        accuracyM: fix.accuracyM,
        capturedAtUtcMs: fix.tsUtcMs,
        source: fix.source,
        note: const Value(null),
        demo: Value(fix.demo),
        createdAtUtcMs: now,
      ),
    );
    emit(
      state.copyWith(
        status: ParkingCaptureStatus.saved,
        savedParkingId: id,
        clearPending: true,
        clearError: true,
        pendingFix: null,
      ),
    );
  }

  Future<bool> updateNote(int parkingId, String? note) async {
    try {
      final trimmed = note?.trim();
      await db.updateParkingNote(
        parkingId,
        trimmed == null || trimmed.isEmpty ? null : trimmed,
      );
      return true;
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Не удалось сохранить заметку: $e'));
      return false;
    }
  }

  Future<String?> attachPhoto(int parkingId, String sourcePath) async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(docs.path, 'parking_photos'));
      await dir.create(recursive: true);
      final ext = p.extension(sourcePath).toLowerCase();
      final safeExt = ext.isEmpty || ext.length > 6 ? '.jpg' : ext;
      final target = File(
        p.join(dir.path, 'parking_${parkingId}_${clock.nowUtcMs()}$safeExt'),
      );
      await File(sourcePath).copy(target.path);
      await db.setParkingPhoto(
        parkingId,
        target.path,
        mimeType: safeExt == '.png' ? 'image/png' : 'image/jpeg',
      );
      if (!isClosed) emit(state.copyWith(clearError: true));
      return target.path;
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(errorMessage: 'Не удалось прикрепить фото: $e'));
      }
      return null;
    }
  }

  /// Explicit one-shot distance request. Never starts continuous GPS.
  Future<void> measureDistanceTo({
    required ParkingLocation parking,
    required bool demo,
  }) async {
    if (state.distanceLoading) return;
    emit(
      state.copyWith(
        distanceLoading: true,
        clearDistance: true,
        clearError: true,
      ),
    );
    try {
      final fix = await location.current(demo: demo);
      final distance = haversineMeters(
        fix.lat,
        fix.lon,
        parking.lat,
        parking.lon,
      );
      emit(
        ParkingState(
          status: state.status,
          errorMessage: state.errorMessage,
          pendingFix: state.pendingFix,
          savedParkingId: state.savedParkingId,
          distanceM: distance,
          distanceAccuracyM: fix.accuracyM,
          distanceLoading: false,
        ),
      );
    } on LocationException catch (e) {
      emit(
        ParkingState(
          status: state.status,
          errorMessage: state.errorMessage,
          pendingFix: state.pendingFix,
          savedParkingId: state.savedParkingId,
          distanceError: e.message,
        ),
      );
    } catch (e) {
      emit(
        ParkingState(
          status: state.status,
          errorMessage: state.errorMessage,
          pendingFix: state.pendingFix,
          savedParkingId: state.savedParkingId,
          distanceError: 'Не удалось измерить расстояние: $e',
        ),
      );
    }
  }

  bool get isBusy => _busy;
}
