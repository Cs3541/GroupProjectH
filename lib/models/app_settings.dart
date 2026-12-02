import 'package:flutter/material.dart';

enum ColorblindMode {
  none,
  protanopia,
  deuteranopia,
  tritanopia,
  highContrast,
}

extension ColorblindModeInfo on ColorblindMode {
  String get label {
    switch (this) {
      case ColorblindMode.none:
        return 'Standard colors';
      case ColorblindMode.protanopia:
        return 'Protanopia (red-blind)';
      case ColorblindMode.deuteranopia:
        return 'Deuteranopia (green-blind)';
      case ColorblindMode.tritanopia:
        return 'Tritanopia (blue-yellow)';
      case ColorblindMode.highContrast:
        return 'High contrast';
    }
  }

  String get description {
    switch (this) {
      case ColorblindMode.none:
        return 'Uses your chosen theme color.';
      case ColorblindMode.protanopia:
      case ColorblindMode.deuteranopia:
        return 'Blue and orange palette that avoids red/green pairs.';
      case ColorblindMode.tritanopia:
        return 'Red and teal palette that avoids blue/yellow pairs.';
      case ColorblindMode.highContrast:
        return 'Stronger contrast between text and backgrounds.';
    }
  }

  /// True when this mode replaces the user's chosen theme color.
  bool get overridesPalette =>
      this == ColorblindMode.protanopia ||
      this == ColorblindMode.deuteranopia ||
      this == ColorblindMode.tritanopia;
}

const List<String> kFontOptions = [
  'Default',
  'Atkinson Hyperlegible',
  'Lexend',
  'Nunito',
  'Open Sans',
  'Merriweather',
];

const List<Color> kThemeColorOptions = [
  Color(0xFF9552DC), // original app purple
  Color(0xFF1E88E5),
  Color(0xFF00897B),
  Color(0xFF43A047),
  Color(0xFFFB8C00),
  Color(0xFFD81B60),
  Color(0xFFE53935),
  Color(0xFF546E7A),
];

@immutable
class AppSettings {
  final String fontFamily;
  final int seedColorValue;
  final ColorblindMode colorblindMode;

  /// true = simple logging (essentials only), false = detailed logging.
  final bool simpleLogging;

  /// Multiplier applied on top of the system text size.
  final double textScale;

  const AppSettings({
    required this.fontFamily,
    required this.seedColorValue,
    required this.colorblindMode,
    required this.simpleLogging,
    required this.textScale,
  });

  static const AppSettings defaults = AppSettings(
    fontFamily: 'Default',
    seedColorValue: 0xFF9552DC,
    colorblindMode: ColorblindMode.none,
    simpleLogging: false,
    textScale: 1.0,
  );

  Color get seedColor => Color(seedColorValue);

  AppSettings copyWith({
    String? fontFamily,
    int? seedColorValue,
    ColorblindMode? colorblindMode,
    bool? simpleLogging,
    double? textScale,
  }) {
    return AppSettings(
      fontFamily: fontFamily ?? this.fontFamily,
      seedColorValue: seedColorValue ?? this.seedColorValue,
      colorblindMode: colorblindMode ?? this.colorblindMode,
      simpleLogging: simpleLogging ?? this.simpleLogging,
      textScale: textScale ?? this.textScale,
    );
  }
}