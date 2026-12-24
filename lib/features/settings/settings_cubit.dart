import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';

class SettingsState {
  const SettingsState({
    this.loaded = false,
    this.themeMode = ThemeMode.dark,
    this.demoMode = false,
  });

  final bool loaded;
  final ThemeMode themeMode;
  final bool demoMode;

  SettingsState copyWith({
    bool? loaded,
    ThemeMode? themeMode,
    bool? demoMode,
  }) => SettingsState(
    loaded: loaded ?? this.loaded,
    themeMode: themeMode ?? this.themeMode,
    demoMode: demoMode ?? this.demoMode,
  );
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this.db) : super(const SettingsState()) {
    _sub = db.watchSettings().listen(_onSettings, onError: (_) {});
  }

  final AppDatabase db;
  StreamSubscription<Map<String, String>>? _sub;

  void _onSettings(Map<String, String> values) {
    final mode = switch (values['theme_mode']) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
    emit(
      SettingsState(
        loaded: true,
        themeMode: mode,
        demoMode: values['demo_mode'] == 'true',
      ),
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await db.setSetting('theme_mode', switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
      ThemeMode.dark => 'dark',
    });
  }

  Future<void> setDemoMode(bool enabled) async {
    await db.setSetting('demo_mode', enabled ? 'true' : null);
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
