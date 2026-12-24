import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/dashboard/live_dashboard_screen.dart';
import '../features/diagnostics/diagnostics_screen.dart';
import '../features/diagnostics/engineering_screen.dart';
import '../features/garage/vehicle_detail_screen.dart';
import '../features/garage/vehicle_edit_screen.dart';
import '../features/home/home_screen.dart';
import '../features/parking/parking_screen.dart';
import '../features/recording/recorder_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/trips/trip_detail_screen.dart';
import '../features/trips/trips_screen.dart';
import 'shell.dart';

GoRouter buildRouter() {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final shellKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ShellScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            navigatorKey: shellKey,
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/trips',
                builder: (context, state) => const TripsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/diagnostics',
                builder: (context, state) => const DiagnosticsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/recorder',
        builder: (context, state) => const RecorderScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/parking',
        builder: (context, state) => const ParkingScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/dashboard',
        builder: (context, state) => const LiveDashboardScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/engineering',
        builder: (context, state) => const EngineeringScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/vehicle',
        builder: (context, state) => const VehicleDetailScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/vehicle/edit',
        builder: (context, state) => VehicleEditScreen(
          vehicleId: int.tryParse(state.uri.queryParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/trip/:id',
        builder: (context, state) => TripDetailScreen(
          tripId: int.tryParse(state.pathParameters['id'] ?? '') ?? -1,
        ),
      ),
    ],
  );
}
