import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for ChefLens.
/// Aesthetic: editorial cookbook — warm paper, ink-dark text, single
/// terracotta accent, flat surfaces with hairline dividers (no cards).
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.paper,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.surface,
    required this.surfaceTinted,
    required this.divider,
    required this.dividerStrong,
    required this.accent,
    required this.accentSoft,
    required this.accentInk,
    required this.positive,
    required this.negative,
  });

  /// Page background — warm off-white paper.
  final Color paper;

  /// Primary text + buttons (true monochrome).
  final Color ink;
  final Color inkMuted;
  final Color inkFaint;

  /// Card-like surfaces; mostly flat — use a touch of contrast.
  final Color surface;
  final Color surfaceTinted;

  /// Hairlines.
  final Color divider;
  final Color dividerStrong;

  /// Single warm accent used sparingly.
  final Color accent;
  final Color accentSoft;
  final Color accentInk;

  final Color positive;
  final Color negative;

  static const light = AppPalette(
    paper: Color(0xFFF6F1E7),
    ink: Color(0xFF1B1714),
    inkMuted: Color(0xFF6A6359),
    inkFaint: Color(0xFFA39B8E),
    surface: Color(0xFFFFFEFB),
    surfaceTinted: Color(0xFFEFE7D7),
    divider: Color(0xFFE0D7C5),
    dividerStrong: Color(0xFFC9BFAA),
    accent: Color(0xFFC44E22),
    accentSoft: Color(0xFFF6DEC9),
    accentInk: Color(0xFF6D2A12),
    positive: Color(0xFF2A6B47),
    negative: Color(0xFFB23B2A),
  );

  static const dark = AppPalette(
    paper: Color(0xFF14110F),
    ink: Color(0xFFF4ECDD),
    inkMuted: Color(0xFF9A9384),
    inkFaint: Color(0xFF625B50),
    surface: Color(0xFF1C1815),
    surfaceTinted: Color(0xFF24201B),
    divider: Color(0xFF2D2722),
    dividerStrong: Color(0xFF453E36),
    accent: Color(0xFFE8835A),
    accentSoft: Color(0xFF3A1F12),
    accentInk: Color(0xFFF2C8B0),
    positive: Color(0xFF7BC79B),
    negative: Color(0xFFE8856E),
  );

  @override
  AppPalette copyWith({
    Color? paper,
    Color? ink,
    Color? inkMuted,
    Color? inkFaint,
    Color? surface,
    Color? surfaceTinted,
    Color? divider,
    Color? dividerStrong,
    Color? accent,
    Color? accentSoft,
    Color? accentInk,
    Color? positive,
    Color? negative,
  }) {
    return AppPalette(
      paper: paper ?? this.paper,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      inkFaint: inkFaint ?? this.inkFaint,
      surface: surface ?? this.surface,
      surfaceTinted: surfaceTinted ?? this.surfaceTinted,
      divider: divider ?? this.divider,
      dividerStrong: dividerStrong ?? this.dividerStrong,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      accentInk: accentInk ?? this.accentInk,
      positive: positive ?? this.positive,
      negative: negative ?? this.negative,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      paper: Color.lerp(paper, other.paper, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkFaint: Color.lerp(inkFaint, other.inkFaint, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceTinted: Color.lerp(surfaceTinted, other.surfaceTinted, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      dividerStrong: Color.lerp(dividerStrong, other.dividerStrong, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      accentInk: Color.lerp(accentInk, other.accentInk, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppPalette get colors => Theme.of(this).extension<AppPalette>()!;
}

/// Typography helpers — Fraunces for display, Inter for everything else.
class AppType {
  static TextStyle display(Color color, {double size = 44, double height = 1.02}) =>
      GoogleFonts.fraunces(
        color: color,
        fontSize: size,
        fontWeight: FontWeight.w600,
        letterSpacing: -size * 0.024,
        height: height,
      );

  static TextStyle serif(
    Color color, {
    double size = 22,
    FontWeight weight = FontWeight.w600,
    double height = 1.15,
  }) =>
      GoogleFonts.fraunces(
        color: color,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: -size * 0.018,
        height: height,
      );

  static TextStyle body(
    Color color, {
    double size = 15,
    FontWeight weight = FontWeight.w400,
    double height = 1.55,
  }) =>
      GoogleFonts.inter(
        color: color,
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: 0.0,
      );

  /// Tracking-uppercase eyebrow / label.
  static TextStyle eyebrow(
    Color color, {
    double size = 11,
    FontWeight weight = FontWeight.w700,
  }) =>
      GoogleFonts.inter(
        color: color,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: 1.8,
        height: 1.2,
      );

  static TextStyle button(Color color) => GoogleFonts.inter(
        color: color,
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
      );
}

class AppTheme {
  static ThemeData get light => _build(AppPalette.light, Brightness.light);

  static ThemeData get dark => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette p, Brightness brightness) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: p.ink,
      onPrimary: p.paper,
      secondary: p.accent,
      onSecondary: p.paper,
      surface: p.surface,
      onSurface: p.ink,
      error: p.negative,
      onError: p.paper,
    );

    final inter = GoogleFonts.interTextTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      extensions: [p],
      colorScheme: colorScheme,
      scaffoldBackgroundColor: p.paper,
      canvasColor: p.paper,
      splashFactory: InkSparkle.splashFactory,
      textTheme: TextTheme(
        displayLarge: AppType.display(p.ink, size: 52, height: 1.0),
        displayMedium: AppType.display(p.ink, size: 40, height: 1.05),
        displaySmall: AppType.display(p.ink, size: 32, height: 1.05),
        headlineLarge: AppType.serif(p.ink, size: 28, height: 1.15),
        headlineMedium: AppType.serif(p.ink, size: 24, height: 1.18),
        headlineSmall: AppType.serif(p.ink, size: 20, height: 1.22),
        titleLarge: AppType.serif(p.ink, size: 19, height: 1.25),
        titleMedium: AppType.eyebrow(p.inkMuted, size: 11),
        bodyLarge: AppType.body(p.ink, size: 15),
        bodyMedium: AppType.body(p.inkMuted, size: 14, height: 1.5),
        bodySmall: AppType.body(p.inkMuted, size: 12, height: 1.45),
        labelLarge: AppType.button(p.ink),
        labelMedium: AppType.eyebrow(p.inkMuted),
        labelSmall: AppType.eyebrow(p.inkFaint, size: 10),
      ).apply(fontFamily: inter.bodyLarge?.fontFamily),
      appBarTheme: AppBarTheme(
        backgroundColor: p.paper,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: p.ink, size: 22),
        actionsIconTheme: IconThemeData(color: p.ink, size: 22),
        titleTextStyle: AppType.serif(p.ink, size: 18, weight: FontWeight.w600),
      ),
      iconTheme: IconThemeData(color: p.ink),
      dividerTheme: DividerThemeData(
        color: p.divider,
        thickness: 0.5,
        space: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        isDense: true,
        contentPadding: const EdgeInsets.fromLTRB(0, 14, 0, 14),
        border: UnderlineInputBorder(borderSide: BorderSide(color: p.divider)),
        enabledBorder:
            UnderlineInputBorder(borderSide: BorderSide(color: p.divider)),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: p.ink, width: 1.4),
        ),
        errorBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: p.negative, width: 1.4),
        ),
        focusedErrorBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: p.negative, width: 1.4),
        ),
        labelStyle: AppType.eyebrow(p.inkMuted),
        floatingLabelStyle: AppType.eyebrow(p.ink),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        floatingLabelAlignment: FloatingLabelAlignment.start,
        hintStyle: AppType.body(p.inkFaint, size: 15),
        errorStyle: AppType.body(p.negative, size: 11),
        prefixIconColor: p.inkMuted,
        suffixIconColor: p.inkMuted,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.ink,
          foregroundColor: p.paper,
          disabledBackgroundColor: p.divider,
          disabledForegroundColor: p.inkFaint,
          elevation: 0,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
          textStyle: AppType.button(p.paper),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.ink,
          side: BorderSide(color: p.dividerStrong),
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
          textStyle: AppType.button(p.ink),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.ink,
          textStyle: AppType.button(p.ink),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
        contentTextStyle: AppType.body(p.paper, size: 14),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? p.paper : p.surface,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? p.ink
              : p.divider,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }
}
