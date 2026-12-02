import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'models/app_settings.dart';

/// Original brand color. Still exported so existing files keep compiling.
const Color appColor = Color.fromARGB(255, 149, 82, 220);

/// Success / warning / danger colors that adapt to the colorblind mode.
/// Use in any widget: `Theme.of(context).extension<StatusColors>()!.success`
/// and always pair with an icon or label, never color alone.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  final Color success;
  final Color warning;
  final Color danger;

  const StatusColors({
    required this.success,
    required this.warning,
    required this.danger,
  });

  @override
  StatusColors copyWith({Color? success, Color? warning, Color? danger}) {
    return StatusColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
    );
  }

  @override
  StatusColors lerp(ThemeExtension<StatusColors>? other, double t) {
    if (other is! StatusColors) return this;
    return StatusColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

class _Palette {
  final Color primary, secondary, tertiary, success, warning, danger;
  const _Palette({
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.success,
    required this.warning,
    required this.danger,
  });
}

// Based on the Okabe-Ito colorblind-safe palette.
const _redGreenSafe = _Palette(
  primary: Color(0xFF0072B2), // blue
  secondary: Color(0xFFE69F00), // orange
  tertiary: Color(0xFF56B4E9), // sky blue
  success: Color(0xFF0072B2),
  warning: Color(0xFFF0E442), // yellow
  danger: Color(0xFFD55E00), // vermillion
);

// Avoids blue/yellow confusion: relies on red vs teal.
const _blueYellowSafe = _Palette(
  primary: Color(0xFFD81B60), // magenta-red
  secondary: Color(0xFF00838F), // teal
  tertiary: Color(0xFF6D4C41), // brown
  success: Color(0xFF00838F),
  warning: Color(0xFFFF8F00),
  danger: Color(0xFFB71C1C),
);

_Palette? _paletteFor(ColorblindMode mode) {
  switch (mode) {
    case ColorblindMode.protanopia:
    case ColorblindMode.deuteranopia:
      return _redGreenSafe;
    case ColorblindMode.tritanopia:
      return _blueYellowSafe;
    case ColorblindMode.none:
    case ColorblindMode.highContrast:
      return null;
  }
}

/// Applies the chosen Google font; falls back to the base theme on failure.
///
/// Uses GoogleFonts.getFont per style (instead of getTextTheme) so it works
/// with any google_fonts version, including ones whose TextTheme type clashes
/// with Flutter's.
TextTheme applyFont(String family, TextTheme base) {
  if (family == 'Default') return base;
  try {
    TextStyle? f(TextStyle? s) => GoogleFonts.getFont(family, textStyle: s);
    return base.copyWith(
      displayLarge: f(base.displayLarge),
      displayMedium: f(base.displayMedium),
      displaySmall: f(base.displaySmall),
      headlineLarge: f(base.headlineLarge),
      headlineMedium: f(base.headlineMedium),
      headlineSmall: f(base.headlineSmall),
      titleLarge: f(base.titleLarge),
      titleMedium: f(base.titleMedium),
      titleSmall: f(base.titleSmall),
      bodyLarge: f(base.bodyLarge),
      bodyMedium: f(base.bodyMedium),
      bodySmall: f(base.bodySmall),
      labelLarge: f(base.labelLarge),
      labelMedium: f(base.labelMedium),
      labelSmall: f(base.labelSmall),
    );
  } catch (_) {
    return base;
  }
}

ThemeData buildAppTheme(AppSettings s) {
  final palette = _paletteFor(s.colorblindMode);
  final seed = palette?.primary ?? s.seedColor;
  final highContrast = s.colorblindMode == ColorblindMode.highContrast;

  var scheme = ColorScheme.fromSeed(
    seedColor: seed,
    contrastLevel: highContrast ? 1.0 : 0.0,
  );

  if (palette != null) {
    scheme = scheme.copyWith(
      primary: palette.primary,
      onPrimary: Colors.white,
      secondary: palette.secondary,
      tertiary: palette.tertiary,
      error: palette.danger,
    );
  }

  final status = palette != null
      ? StatusColors(
          success: palette.success,
          warning: palette.warning,
          danger: palette.danger,
        )
      : StatusColors(
          success: const Color(0xFF2E7D32),
          warning: const Color(0xFFF9A825),
          danger: scheme.error,
        );

  final base = ThemeData(
    canvasColor: seed, // preserved from your original theme
    colorScheme: scheme,
    useMaterial3: true,
  );

  final textTheme = applyFont(s.fontFamily, base.textTheme);

  return base.copyWith(
    textTheme: textTheme,
    primaryTextTheme: applyFont(s.fontFamily, base.primaryTextTheme),
    extensions: [status],
  );
}