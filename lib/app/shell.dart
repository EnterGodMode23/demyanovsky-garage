import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/recording/trip_recorder_bloc.dart';
import '../features/settings/settings_cubit.dart';
import '../l10n/generated/app_localizations.dart';

class ShellScaffold extends StatelessWidget {
  const ShellScaffold({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Persistent recording strip keeps an active drive visible from any tab.
          BlocBuilder<TripRecorderBloc, TripRecorderState>(
            builder: (context, state) {
              if (!state.isActive) return const SizedBox.shrink();
              final scheme = Theme.of(context).colorScheme;
              return Material(
                color: scheme.error.withValues(alpha: 0.14),
                child: InkWell(
                  onTap: () => context.push('/recorder'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.fiber_manual_record,
                          size: 14,
                          color: scheme.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Идёт запись поездки · ${((state.snapshot?.distanceM ?? 0) / 1000).toStringAsFixed(2)} км',
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const Icon(Icons.chevron_right, size: 18),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          BlocBuilder<SettingsCubit, SettingsState>(
            builder: (context, settings) {
              if (!settings.demoMode) return const SizedBox.shrink();
              return Container(
                width: double.infinity,
                color: const Color(0xFFF2B24C).withValues(alpha: 0.16),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.science_outlined,
                      size: 13,
                      color: Color(0xFFF2B24C),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Демо-режим: синтетические данные',
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: const Color(0xFFF2B24C)),
                    ),
                  ],
                ),
              );
            },
          ),
          NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) => navigationShell.goBranch(index),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.garage_outlined),
                selectedIcon: const Icon(Icons.garage),
                label: l10n.navGarage,
              ),
              NavigationDestination(
                icon: const Icon(Icons.route_outlined),
                selectedIcon: const Icon(Icons.route),
                label: l10n.navTrips,
              ),
              NavigationDestination(
                icon: const Icon(Icons.monitor_heart_outlined),
                selectedIcon: const Icon(Icons.monitor_heart),
                label: l10n.navDiagnostics,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
