import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/obd/obd_session.dart';
import '../core/recording/export_service.dart';
import '../core/theme/app_theme.dart';
import '../features/connection/obd_connection_bloc.dart';
import '../features/dashboard/telemetry_cubit.dart';
import '../features/diagnostics/diagnostics_cubit.dart';
import '../features/garage/garage_cubit.dart';
import '../features/parking/parking_cubit.dart';
import '../features/recording/trip_recorder_bloc.dart';
import '../features/settings/settings_cubit.dart';
import '../l10n/generated/app_localizations.dart';
import 'dependencies.dart';
import 'router.dart';

class GarageApp extends StatefulWidget {
  const GarageApp({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<GarageApp> createState() => _GarageAppState();
}

class _GarageAppState extends State<GarageApp> {
  late final SettingsCubit _settings;
  late final GarageCubit _garage;
  late final TelemetryCubit _telemetry;
  late final DiagnosticsCubit _diagnostics;
  late final ObdConnectionBloc _obd;
  late final TripRecorderBloc _recorder;
  late final ParkingCubit _parking;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final deps = widget.deps;
    _settings = SettingsCubit(deps.db);
    _garage = GarageCubit(deps.db);
    _telemetry = TelemetryCubit(deps.clock);
    _diagnostics = DiagnosticsCubit(deps.db);
    _obd = ObdConnectionBloc(
      db: deps.db,
      clock: deps.clock,
      onSessionChanged: _onSessionChanged,
      bluetoothPermission: deps.bluetoothPermission,
      transportFactory: deps.obdTransportFactory,
    );
    _recorder = TripRecorderBloc(deps.recording);
    _parking = ParkingCubit(
      db: deps.db,
      location: deps.location,
      clock: deps.clock,
    );
    _router = buildRouter();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _recorder.add(const RecorderRecoveryRequested());
    });
  }

  void _onSessionChanged(ObdSession? session) {
    widget.deps.recording.attachObdSession(session);
    _telemetry.attach(session);
    _diagnostics.reset();
  }

  @override
  void dispose() {
    _router.dispose();
    _obd.close();
    _recorder.close();
    _parking.close();
    _garage.close();
    _telemetry.close();
    _diagnostics.close();
    _settings.close();
    widget.deps.recording.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deps = widget.deps;
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AppDependencies>.value(value: deps),
        RepositoryProvider<ExportService>.value(value: deps.exports),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<SettingsCubit>.value(value: _settings),
          BlocProvider<GarageCubit>.value(value: _garage),
          BlocProvider<TelemetryCubit>.value(value: _telemetry),
          BlocProvider<DiagnosticsCubit>.value(value: _diagnostics),
          BlocProvider<ObdConnectionBloc>.value(value: _obd),
          BlocProvider<TripRecorderBloc>.value(value: _recorder),
          BlocProvider<ParkingCubit>.value(value: _parking),
        ],
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, settings) {
            return MaterialApp.router(
              onGenerateTitle: (context) =>
                  AppLocalizations.of(context).appTitle,
              debugShowCheckedModeBanner: false,
              theme: buildGarageTheme(Brightness.light),
              darkTheme: buildGarageTheme(Brightness.dark),
              themeMode: settings.themeMode,
              routerConfig: _router,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              localeResolutionCallback: (locale, supported) {
                for (final s in supported) {
                  if (s.languageCode == locale?.languageCode) return s;
                }
                return const Locale('ru');
              },
            );
          },
        ),
      ),
    );
  }
}
