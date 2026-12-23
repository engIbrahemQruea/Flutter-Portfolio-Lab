import 'package:dvld/core/helpers/constance.dart';
import 'package:dvld/core/helpers/shared_pref_helper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Manages the application-wide [ThemeMode] and persists selection locally.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._sharedPrefHelper)
    : super(_loadInitialTheme(_sharedPrefHelper));

  final SharedPrefHelper _sharedPrefHelper;

  static ThemeMode _loadInitialTheme(SharedPrefHelper sharedPrefHelper) {
    final stored = sharedPrefHelper.getString(sharedPrefKeyThemeMode);
    return stored == 'light' ? ThemeMode.light : ThemeMode.dark;
  }

  /// Toggles between [ThemeMode.dark] and [ThemeMode.light].
  void toggleTheme() {
    final nextMode = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    setThemeMode(nextMode);
  }

  /// Sets [mode] and persists it when it differs from the current state.
  void setThemeMode(ThemeMode mode) {
    if (state == mode) return;
    emit(mode);
    _sharedPrefHelper.setData(
      sharedPrefKeyThemeMode,
      mode == ThemeMode.light ? 'light' : 'dark',
    );
  }
}
