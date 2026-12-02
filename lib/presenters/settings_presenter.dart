import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';

/// Holds the current [AppSettings], notifies the UI on change, and persists
/// to the device. Use `SettingsPresenter.instance` anywhere in the app.
class SettingsPresenter extends ChangeNotifier {
  SettingsPresenter._();
  static final SettingsPresenter instance = SettingsPresenter._();

  static const _kFont = 'settings_font';
  static const _kColor = 'settings_color';
  static const _kColorblind = 'settings_colorblind';
  static const _kSimple = 'settings_simple_logging';
  static const _kTextScale = 'settings_text_scale';

  AppSettings _settings = AppSettings.defaults;
  SharedPreferences? _prefs;

  AppSettings get settings => _settings;
  bool get isSimpleLogging => _settings.simpleLogging;

  /// Call once in main() before runApp.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    const d = AppSettings.defaults;

    final font = prefs.getString(_kFont) ?? d.fontFamily;
    final cbName = prefs.getString(_kColorblind);

    _settings = AppSettings(
      fontFamily: kFontOptions.contains(font) ? font : d.fontFamily,
      seedColorValue: prefs.getInt(_kColor) ?? d.seedColorValue,
      colorblindMode: ColorblindMode.values.firstWhere(
        (m) => m.name == cbName,
        orElse: () => d.colorblindMode,
      ),
      simpleLogging: prefs.getBool(_kSimple) ?? d.simpleLogging,
      textScale: (prefs.getDouble(_kTextScale) ?? d.textScale).clamp(0.8, 1.6),
    );
    notifyListeners();
  }

  Future<void> setFont(String family) =>
      _update(_settings.copyWith(fontFamily: family));

  Future<void> setSeedColor(int colorValue) =>
      _update(_settings.copyWith(seedColorValue: colorValue));

  Future<void> setColorblindMode(ColorblindMode mode) =>
      _update(_settings.copyWith(colorblindMode: mode));

  Future<void> setSimpleLogging(bool value) =>
      _update(_settings.copyWith(simpleLogging: value));

  Future<void> setTextScale(double scale) =>
      _update(_settings.copyWith(textScale: scale));

  Future<void> reset() => _update(AppSettings.defaults);

  Future<void> _update(AppSettings next) async {
    _settings = next;
    notifyListeners(); // update UI immediately, save after
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString(_kFont, next.fontFamily);
    await prefs.setInt(_kColor, next.seedColorValue);
    await prefs.setString(_kColorblind, next.colorblindMode.name);
    await prefs.setBool(_kSimple, next.simpleLogging);
    await prefs.setDouble(_kTextScale, next.textScale);
  }
}