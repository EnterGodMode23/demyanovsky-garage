import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/database/app_database.dart';
import '../../core/obd/elm327.dart';
import '../../core/obd/obd_session.dart';
import '../../core/obd/response_parser.dart';

class DiagnosticsState {
  const DiagnosticsState({
    this.loading = false,
    this.snapshot,
    this.errorCode,
    this.errorMessage,
    this.history,
  });

  final bool loading;
  final DiagnosticSnapshot? snapshot;
  final String? errorCode;
  final String? errorMessage;
  final List<DtcCode>? history;

  DiagnosticsState copyWith({
    bool? loading,
    DiagnosticSnapshot? snapshot,
    bool clearSnapshot = false,
    String? errorCode,
    String? errorMessage,
    bool clearError = false,
  }) => DiagnosticsState(
    loading: loading ?? this.loading,
    snapshot: clearSnapshot ? null : snapshot ?? this.snapshot,
    errorCode: clearError ? null : errorCode ?? this.errorCode,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}

/// One-shot diagnostic scan (monitors, stored/pending/permanent DTCs, VIN).
/// The live poller is paused inside [ObdSession.readDiagnostics] and resumed
/// after the scan when the session is still connected.
class DiagnosticsCubit extends Cubit<DiagnosticsState> {
  DiagnosticsCubit(this.db) : super(const DiagnosticsState());

  final AppDatabase db;
  bool _busy = false;

  Future<DiagnosticSnapshot?> read({
    required ObdSession session,
    required int vehicleId,
  }) async {
    if (session.vehicleId != null && session.vehicleId != vehicleId) {
      emit(
        const DiagnosticsState(
          errorCode: 'vehicle_mismatch',
          errorMessage: 'Переподключите адаптер для выбранного автомобиля.',
        ),
      );
      return null;
    }
    if (_busy) return state.snapshot;
    _busy = true;
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final snapshot = await session.readDiagnostics();
      try {
        await _persist(vehicleId, snapshot);
      } catch (_) {
        // Reading is useful even if a history row could not be saved.
      }
      emit(DiagnosticsState(snapshot: snapshot));
      return snapshot;
    } on ObdConnectException catch (e) {
      emit(
        state.copyWith(
          loading: false,
          errorCode: e.code,
          errorMessage: e.message,
        ),
      );
      return null;
    } on ElmException catch (e) {
      emit(
        state.copyWith(
          loading: false,
          errorCode: e.code,
          errorMessage: e.message.isEmpty
              ? 'Ошибка диагностического запроса'
              : e.message,
        ),
      );
      return null;
    } catch (e) {
      emit(
        state.copyWith(
          loading: false,
          errorCode: 'diagnostics_failed',
          errorMessage: 'Не удалось считать диагностику: $e',
        ),
      );
      return null;
    } finally {
      _busy = false;
      try {
        session.startPolling();
      } catch (_) {}
    }
  }

  void reset() {
    if (isClosed) return;
    emit(const DiagnosticsState());
  }

  Future<void> _persist(int vehicleId, DiagnosticSnapshot snap) async {
    final monitor = snap.monitor;
    final stored = snap.storedResult.codes;
    final totalCodes =
        stored.length +
        snap.pendingResult.codes.length +
        snap.permanentResult.codes.length;
    final incomplete = monitor?.items.where((i) => i.incomplete).length ?? 0;
    final supported = monitor?.items.where((i) => i.supported).length ?? 0;
    final hasError = snap.hasAnyError;
    final severity = totalCodes > 0 || monitor?.milOn == true
        ? 'error'
        : hasError
        ? 'warning'
        : 'normal';
    final title = totalCodes == 0
        ? 'Сканирование: сохранённых кодов нет'
        : 'Сканирование: найдено кодов — $totalCodes';
    final descParts = <String>[
      'stored ${stored.length}, pending ${snap.pendingResult.codes.length}, permanent ${snap.permanentResult.codes.length}',
      if (monitor != null)
        'MIL ${monitor.milOn ? 'вкл' : 'выкл'}, мониторов готово ${supported - incomplete}/$supported',
      if (snap.monitorError != null) '0101 ошибка: ${snap.monitorError}',
      if (!snap.storedResult.ok) 'mode 03: ${snap.storedResult.error}',
      if (!snap.pendingResult.ok) 'mode 07: ${snap.pendingResult.error}',
      if (!snap.permanentResult.ok) 'mode 0A: ${snap.permanentResult.error}',
    ];
    await db.insertDiagnosticEvent(
      DiagnosticEventsCompanion.insert(
        vehicleId: vehicleId,
        kind: 'scan',
        title: title,
        description: Value(descParts.join('; ')),
        severity: severity,
        source: snap.demo ? 'demo_scan' : 'obd_scan',
        snapshotJson: Value(jsonEncode(snap.toJson())),
        demo: Value(snap.demo),
        tsUtcMs: snap.tsUtcMs,
      ),
    );

    Future<void> codeEvent(
      DtcCode dtc,
      String category,
      String severity,
      String text,
    ) => db.insertDiagnosticEvent(
      DiagnosticEventsCompanion.insert(
        vehicleId: vehicleId,
        kind: 'dtc',
        title: '${dtc.code} · $category',
        description: Value(text),
        severity: severity,
        code: Value(dtc.code),
        source: snap.demo ? 'demo_scan' : 'obd_scan',
        demo: Value(snap.demo),
        tsUtcMs: snap.tsUtcMs,
      ),
    );

    final seen = <String>{};
    for (final dtc in snap.permanentResult.codes) {
      if (seen.add('perm:${dtc.code}')) {
        await codeEvent(
          dtc,
          'permanent',
          'error',
          'Постоянный код (mode 0A). Сброс недоступен из приложения.',
        );
      }
    }
    for (final dtc in stored) {
      if (seen.add('stored:${dtc.code}')) {
        await codeEvent(
          dtc,
          'stored',
          'error',
          'Подтверждённый сохранённый код (mode 03).',
        );
      }
    }
    for (final dtc in snap.pendingResult.codes) {
      if (seen.add('pending:${dtc.code}')) {
        await codeEvent(dtc, 'pending', 'warning', 'Ожидающий код (mode 07).');
      }
    }
  }
}
