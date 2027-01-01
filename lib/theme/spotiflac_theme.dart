import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:spotiflac/models/theme_settings.dart';
import 'package:spotiflac/theme/app_motion.dart';
import 'package:spotiflac/theme/app_tokens.dart';

/// Flutter counterpart of SpotiFLAC's iPhone visual system. Reference values come
/// from AccentColor.colorset, Components.swift, PlayerViews.swift and Motion.md
/// in the SpotiFLAC project; keep this palette independent of wallpaper colors.
@immutable
class SpotiFLACTheme extends ThemeExtension<SpotiFLACTheme> {
  const SpotiFLACTheme({
    this.chromeSurface,
    this.accent = SpotiFLACAccent.red,
    this.useSystemFont = false,
    this.fontFamily,
    this.glassClarity = kDefaultSpotiFLACGlassClarity,
    this.glassOutlines = true,
  });

  final Color? chromeSurface;
  final SpotiFLACAccent accent;
  final bool useSystemFont;
  final String? fontFamily;
  final double glassClarity;
  final bool glassOutlines;

  static double glassClarityOf(BuildContext context) =>
      Theme.of(context).extension<SpotiFLACTheme>()?.glassClarity ??
      kDefaultSpotiFLACGlassClarity;

  static bool glassOutlinesOf(BuildContext context) =>
      Theme.of(context).extension<SpotiFLACTheme>()?.glassOutlines ?? true;

  /// A single translucent fill for controls inside an existing glass surface.
  static Color controlFill(BuildContext context, {bool enabled = true}) {
    final theme = Theme.of(context);
    return theme.colorScheme.onSurface.withValues(
      alpha: !enabled
          ? 0.04
          : theme.brightness == Brightness.dark
          ? 0.10
          : 0.07,
    );
  }

  /// Separators blend with their group, keeping definition on pages and sheets.
  static Color metadataDividerColor(BuildContext context) {
    final theme = Theme.of(context);
    return theme.colorScheme.onSurface.withValues(
      alpha: theme.brightness == Brightness.dark ? 0.14 : 0.17,
    );
  }

  static double chromeOpacity(BuildContext context) {
    final theme = Theme.of(context);
    if (theme.extension<SpotiFLACTheme>()?.chromeSurface != null) return 0.36;
    // Light glass needs more fill to keep dark subtitles readable over black.
    return theme.brightness == Brightness.dark ? 0.60 : 0.70;
  }

  static double navigationOpacity(BuildContext context) {
    final theme = Theme.of(context);
    if (theme.extension<SpotiFLACTheme>()?.chromeSurface != null) return 0.24;
    return theme.brightness == Brightness.dark ? 0.36 : 0.49;
  }

  static const lightAccent = Color.fromRGBO(204, 46, 51, 1);
  // iOS dark systemRed: accent text stays readable on #1C1C1E cells.
  static const darkAccent = Color.fromRGBO(255, 69, 58, 1);

  static Color accentColor(SpotiFLACAccent accent, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final color = switch (accent) {
      SpotiFLACAccent.red => const CupertinoDynamicColor.withBrightness(
        color: lightAccent,
        darkColor: darkAccent,
      ),
      SpotiFLACAccent.orange => CupertinoColors.systemOrange,
      SpotiFLACAccent.green => CupertinoColors.systemGreen,
      SpotiFLACAccent.teal => CupertinoColors.systemTeal,
      SpotiFLACAccent.blue => CupertinoColors.systemBlue,
      SpotiFLACAccent.purple => CupertinoColors.systemPurple,
      SpotiFLACAccent.pink => CupertinoColors.systemPink,
    };
    // Accents also label links and small controls on white surfaces.
    if (!dark && accent == SpotiFLACAccent.green) {
      return const Color(0xff24863d);
    }
    return dark ? color.darkColor : color.highContrastColor;
  }

  static final tokens = AppTokens.standard.copyWith(
    radiusBadge: 5,
    radiusThumb: 6,
    radiusCover: 10,
    radiusControl: 12,
    radiusCard: 12,
    radiusSheet: 32,
    coverMini: 38,
    headerExpandedTitleSize: 34,
    headerCollapsedTitleSize: 17,
    motionFast: const Duration(milliseconds: 180),
    motionMedium: const Duration(milliseconds: 220),
    motionSlow: const Duration(milliseconds: 380),
    rowPaddingH: 16,
    rowPaddingV: 10,
    rowPaddingVCompact: 8,
    rowIconGap: 12,
    rowIconDividerIndent: 52,
    rowChevronSize: 18,
    rowMinHeight: 28,
    trackRowPaddingV: 12,
    headerSubtitleSize: 20,
    lyricsLineHeight: 1.3,
    lyricsLinePaddingV: 16,
    playerControlGap: 12,
    dialogInsetH: 24,
  );

  // Theme construction includes seeded color generation and typography. Reuse
  // identical themes across routes; bound artwork-derived variants so browsing
  // many artists cannot grow the cache indefinitely. Platform is part of the
  // key because it controls fonts and route transitions.
  static final _themeCache =
      <
        (
          TargetPlatform,
          Brightness,
          Color?,
          SpotiFLACAccent,
          bool,
          String?,
          bool,
        ),
        ThemeData
      >{};

  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  static ThemeData build(
    Brightness brightness, {
    Color? chromeSurface,
    SpotiFLACAccent accent = SpotiFLACAccent.red,
    bool useSystemFont = false,
    String? fontFamily,
    double glassClarity = kDefaultSpotiFLACGlassClarity,
    bool glassOutlines = true,
    bool highContrast = false,
  }) {
    final key = (
      defaultTargetPlatform,
      brightness,
      chromeSurface,
      accent,
      useSystemFont,
      fontFamily,
      highContrast,
    );
    final cached = _themeCache.remove(key);
    if (cached != null) {
      _themeCache[key] = cached;
      return _withGlassPreferences(cached, glassClarity, glassOutlines);
    }
    final theme = _build(
      brightness,
      chromeSurface: chromeSurface,
      selectedAccent: accent,
      useSystemFont: useSystemFont,
      fontFamily: fontFamily,
      highContrast: highContrast,
    );
    if (_themeCache.length >= 16) {
      _themeCache.remove(_themeCache.keys.first);
    }
    _themeCache[key] = theme;
    return _withGlassPreferences(theme, glassClarity, glassOutlines);
  }

  // Moving the clarity slider only changes the material, not typography or
  // seeded colors. Keep the expensive base theme cached independently.
  static ThemeData _withGlassPreferences(
    ThemeData theme,
    double value,
    bool outlines,
  ) {
    final clarity = normalizeSpotiFLACGlassClarity(value);
    final preferences = theme.extension<SpotiFLACTheme>()!;
    if (preferences.glassClarity == clarity &&
        preferences.glassOutlines == outlines) {
      return theme;
    }
    return theme.copyWith(
      extensions: [
        for (final extension in theme.extensions.values)
          if (extension is SpotiFLACTheme)
            extension.copyWith(glassClarity: clarity, glassOutlines: outlines)
          else
            extension,
      ],
    );
  }

  /// Rebuild local surfaces without losing the user's SpotiFLAC preferences.
  static ThemeData fromContext(
    BuildContext context, {
    Brightness? brightness,
    Color? chromeSurface,
  }) {
    final theme = Theme.of(context);
    final preferences = theme.extension<SpotiFLACTheme>();
    return build(
      brightness ?? theme.brightness,
      chromeSurface: chromeSurface,
      accent: preferences?.accent ?? SpotiFLACAccent.red,
      useSystemFont: preferences?.useSystemFont ?? false,
      fontFamily: preferences?.fontFamily,
      glassClarity: preferences?.glassClarity ?? kDefaultSpotiFLACGlassClarity,
      glassOutlines: preferences?.glassOutlines ?? true,
      highContrast: MediaQuery.maybeHighContrastOf(context) ?? false,
    );
  }

  static ThemeData _build(
    Brightness brightness, {
    Color? chromeSurface,
    required SpotiFLACAccent selectedAccent,
    required bool useSystemFont,
    String? fontFamily,
    required bool highContrast,
  }) {
    final dark = brightness == Brightness.dark;
    final accent = accentColor(selectedAccent, brightness);
    final foreground = dark ? Colors.white : Colors.black;
    final surface = dark ? Colors.black : Colors.white;
    final grouped = dark ? const Color(0xff1c1c1e) : const Color(0xfff2f2f7);
    final secondary = dark ? const Color(0xff98989f) : const Color(0xff6c6c70);
    final scheme =
        ColorScheme.fromSeed(
          seedColor: accent,
          brightness: brightness,
        ).copyWith(
          primary: accent,
          onPrimary: accent.computeLuminance() < 0.179
              ? Colors.white
              : Colors.black,
          primaryContainer: grouped,
          onPrimaryContainer: accent,
          secondary: accent,
          onSecondary: Colors.white,
          secondaryContainer: grouped,
          onSecondaryContainer: foreground,
          surface: surface,
          onSurface: foreground,
          surfaceContainerLowest: surface,
          surfaceContainerLow: grouped,
          surfaceContainer: grouped,
          surfaceContainerHigh: chromeSurface == null
              ? (dark ? const Color(0xff2c2c2e) : grouped)
              : Color.lerp(chromeSurface, Colors.black, 0.16),
          surfaceContainerHighest: dark
              ? const Color(0xff3a3a3c)
              : const Color(0xffe5e5ea),
          onSurfaceVariant: secondary,
          outline: secondary,
          outlineVariant: dark
              ? const Color(0xff38383a)
              : const Color(0xffc6c6c8),
          surfaceTint: Colors.transparent,
        );
    // Cupertino's font proxies resolve to SF on Apple and the platform fallback
    // elsewhere. Inter remains the default on other platforms unless opted out.
    final apple =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
    final type = CupertinoThemeData(brightness: brightness).textTheme;
    final text = type.textStyle.copyWith(
      inherit: true,
      color: foreground,
      fontFamily:
          fontFamily ??
          (apple || useSystemFont ? type.textStyle.fontFamily : 'Inter'),
    );
    final display = type.navLargeTitleTextStyle.copyWith(
      inherit: true,
      color: foreground,
      fontFamily:
          fontFamily ??
          (apple || useSystemFont
              ? type.navLargeTitleTextStyle.fontFamily
              : 'Inter'),
    );
    // Supply complete styles: replacing a Material role with a bare TextStyle
    // loses its system family and retains Material tracking in other roles.
    // Keep SpotiFLACTheme's base typography compatible with existing bottom-bar
    // line metrics and `fontVariations == null` assertions, while exposing the
    // DNA leading/size helpers for Apple Music screens in later phases.
    final bool useInterTracking =
        fontFamily == null && !apple && !useSystemFont;
    TextStyle roleStyle(
      TextStyle baseStyle, {
      required double size,
      required FontWeight weight,
      required double sfTracking,
      required double interTracking,
      Color? color,
    }) {
      return baseStyle.copyWith(
        fontSize: size,
        fontWeight: weight,
        letterSpacing: useInterTracking ? interTracking : sfTracking,
        color: color,
      );
    }

    final typography = TextTheme(
      displayLarge: roleStyle(
        display,
        size: 57,
        weight: FontWeight.w700,
        sfTracking: 0.0,
        interTracking: -0.4,
      ),
      displayMedium: roleStyle(
        display,
        size: 45,
        weight: FontWeight.w700,
        sfTracking: 0.0,
        interTracking: -0.4,
      ),
      displaySmall: roleStyle(
        display,
        size: 36,
        weight: FontWeight.w700,
        sfTracking: 0.0,
        interTracking: -0.4,
      ),
      headlineLarge: roleStyle(
        display,
        size: 34,
        weight: FontWeight.w700,
        sfTracking: 0.40,
        interTracking: -0.35,
      ),
      headlineMedium: roleStyle(
        display,
        size: 28,
        weight: FontWeight.w700,
        sfTracking: 0.38,
        interTracking: -0.30,
      ),
      headlineSmall: roleStyle(
        display,
        size: 22,
        weight: FontWeight.w700,
        sfTracking: -0.26,
        interTracking: -0.25,
      ),
      titleLarge: roleStyle(
        display,
        size: 20,
        weight: FontWeight.w600,
        sfTracking: -0.45,
        interTracking: -0.30,
      ),
      titleMedium: roleStyle(
        text,
        size: 17,
        weight: FontWeight.w600,
        sfTracking: -0.43,
        interTracking: -0.35,
      ),
      titleSmall: roleStyle(
        text,
        size: 15,
        weight: FontWeight.w600,
        sfTracking: -0.23,
        interTracking: -0.18,
      ),
      bodyLarge: roleStyle(
        text,
        size: 17,
        weight: FontWeight.w400,
        sfTracking: -0.43,
        interTracking: -0.35,
      ),
      bodyMedium: roleStyle(
        text,
        size: 15,
        weight: FontWeight.w400,
        sfTracking: -0.23,
        interTracking: -0.18,
      ),
      bodySmall: roleStyle(
        text,
        size: 13,
        weight: FontWeight.w400,
        sfTracking: -0.08,
        interTracking: -0.05,
        color: secondary,
      ),
      labelLarge: roleStyle(
        text,
        size: 16,
        weight: FontWeight.w600,
        sfTracking: -0.31,
        interTracking: -0.25,
      ),
      labelMedium: roleStyle(
        text,
        size: 13,
        weight: FontWeight.w500,
        sfTracking: -0.08,
        interTracking: -0.05,
      ),
      labelSmall: roleStyle(
        text,
        size: 11,
        weight: FontWeight.w500,
        sfTracking: -0.24,
        interTracking: -0.24,
        color: secondary,
      ),
    );
    final appleColors = AppleMusicColors.resolve(
      brightness: brightness,
      highContrast: highContrast,
      elevated: chromeSurface != null,
    );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: surface,
      fontFamily: text.fontFamily,
      splashFactory: NoSplash.splashFactory,
      extensions: <ThemeExtension<dynamic>>[
        SpotiFLACTheme(
          chromeSurface: chromeSurface,
          accent: selectedAccent,
          useSystemFont: useSystemFont,
          fontFamily: fontFamily,
        ),
        tokens,
        appleColors,
      ],
    );
    final controlShape = tokens.superellipseShape(tokens.radiusControl);
    return base.copyWith(
      textTheme: typography,
      primaryTextTheme: typography.apply(
        bodyColor: scheme.onPrimary,
        displayColor: scheme.onPrimary,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: SpringPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: accent,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: text.copyWith(fontWeight: FontWeight.w600),
      ),
      cardTheme: CardThemeData(
        color: grouped,
        elevation: 0,
        shape: controlShape,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 0.5,
        space: 0.5,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: accent,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        shape: controlShape,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: controlShape,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: controlShape),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(shape: controlShape),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: grouped,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: grouped,
        surfaceTintColor: Colors.transparent,
        constraints: const BoxConstraints(maxWidth: 640),
        shape: tokens.superellipseSheet,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: grouped,
        shape: controlShape,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.surfaceContainerHigh,
        contentTextStyle: text.copyWith(fontSize: 15, color: foreground),
        actionTextColor: accent,
        disabledActionTextColor: secondary,
        closeIconColor: foreground,
        elevation: 0,
        insetPadding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        shape: tokens.superellipseShape(
          24,
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
      ),
    );
  }

  @override
  SpotiFLACTheme copyWith({
    Color? chromeSurface,
    SpotiFLACAccent? accent,
    bool? useSystemFont,
    String? fontFamily,
    double? glassClarity,
    bool? glassOutlines,
  }) => SpotiFLACTheme(
    chromeSurface: chromeSurface ?? this.chromeSurface,
    accent: accent ?? this.accent,
    useSystemFont: useSystemFont ?? this.useSystemFont,
    fontFamily: fontFamily ?? this.fontFamily,
    glassClarity: glassClarity ?? this.glassClarity,
    glassOutlines: glassOutlines ?? this.glassOutlines,
  );

  @override
  SpotiFLACTheme lerp(covariant SpotiFLACTheme? other, double t) =>
      SpotiFLACTheme(
        chromeSurface: Color.lerp(chromeSurface, other?.chromeSurface, t),
        accent: t < 0.5 ? accent : other?.accent ?? accent,
        fontFamily: t < 0.5 ? fontFamily : other?.fontFamily,
        useSystemFont: t < 0.5
            ? useSystemFont
            : other?.useSystemFont ?? useSystemFont,
        glassClarity:
            glassClarity +
            ((other?.glassClarity ?? glassClarity) - glassClarity) * t,
        glassOutlines: t < 0.5
            ? glassOutlines
            : other?.glassOutlines ?? glassOutlines,
      );
}

extension SpotiFLACThemeContext on BuildContext {
  bool get isSpotiFLAC => Theme.of(this).extension<SpotiFLACTheme>() != null;
}

/// Settings uses iOS's inset grouped surfaces while the music library keeps
/// its artwork-led, plain background.
class SpotiFLACSettingsTheme extends StatelessWidget {
  const SpotiFLACSettingsTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!context.isSpotiFLAC) return child;
    final theme = Theme.of(context);
    final appleColors = context.appleColors;
    final background = appleColors.systemGroupedBackground;
    final group = appleColors.secondarySystemGroupedBackground;
    return Theme(
      data: theme.copyWith(
        scaffoldBackgroundColor: background,
        extensions: [
          for (final extension in theme.extensions.values)
            if (extension is AppTokens)
              extension.copyWith(radiusCard: 24)
            else
              extension,
        ],
        colorScheme: theme.colorScheme.copyWith(
          surface: background,
          surfaceContainer: group,
        ),
        appBarTheme: theme.appBarTheme.copyWith(backgroundColor: background),
      ),
      child: ColoredBox(color: background, child: child),
    );
  }
}

/// Exact iOS 26 / 27.2 ("Made by Sound") Inter Variable type scale from
/// `APPLE_MUSIC_DNA.md`. Surfaces in Phase 1+ opt into these roles directly so
/// [SpotiFLACTheme.build] preserves existing Material/bar line-height invariants.
abstract final class AppleMusicTypography {
  /// [ESTIMATE] Scale multiplier converting logical px to font pt for `opsz`
  /// (`size * 0.75` vs `1.0` clamped to `[14, 32]`).
  static const double opticalSizeScale = 0.75;

  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  static TextStyle _role(
    BuildContext context, {
    required double size,
    required double leading,
    required FontWeight weight,
    required double letterSpacing,
    Color? color,
    bool tabular = false,
  }) {
    final base = Theme.of(context).textTheme.bodyLarge;
    final family = base?.fontFamily ?? 'Inter';
    final resolvedWeight = weight.value < 400
        ? FontWeight.w400
        : (weight.value > 700 ? FontWeight.w700 : weight);
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      height: leading / size,
      fontWeight: resolvedWeight,
      letterSpacing: letterSpacing,
      color: color ?? context.appleColors.label,
      fontFeatures: tabular ? tabularFigures : null,
      fontVariations: family == 'Inter'
          ? [
              FontVariation.weight(resolvedWeight.value.toDouble()),
              FontVariation.opticalSize(
                (size * opticalSizeScale).clamp(14.0, 32.0),
              ),
            ]
          : null,
    );
  }

  static TextStyle largeTitle(
    BuildContext context, {
    FontWeight weight = FontWeight.w700,
    Color? color,
    bool tabular = false,
  }) => _role(
    context,
    size: 34,
    leading: 41,
    weight: weight,
    letterSpacing: -0.2,
    color: color,
    tabular: tabular,
  );

  static TextStyle title1(
    BuildContext context, {
    FontWeight weight = FontWeight.w700,
    Color? color,
    bool tabular = false,
  }) => _role(
    context,
    size: 28,
    leading: 34,
    weight: weight,
    letterSpacing: -0.15,
    color: color,
    tabular: tabular,
  );

  static TextStyle title2(
    BuildContext context, {
    FontWeight weight = FontWeight.w700,
    Color? color,
    bool tabular = false,
  }) => _role(
    context,
    size: 22,
    leading: 28,
    weight: weight,
    letterSpacing: -0.25,
    color: color,
    tabular: tabular,
  );

  static TextStyle title3(
    BuildContext context, {
    FontWeight weight = FontWeight.w600,
    Color? color,
    bool tabular = false,
  }) => _role(
    context,
    size: 20,
    leading: 25,
    weight: weight,
    letterSpacing: -0.30,
    color: color,
    tabular: tabular,
  );

  static TextStyle headline(
    BuildContext context, {
    Color? color,
    bool tabular = false,
  }) => _role(
    context,
    size: 17,
    leading: 22,
    weight: FontWeight.w600,
    letterSpacing: -0.35,
    color: color,
    tabular: tabular,
  );

  static TextStyle body(
    BuildContext context, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    bool tabular = false,
  }) => _role(
    context,
    size: 17,
    leading: 22,
    weight: weight,
    letterSpacing: -0.35,
    color: color,
    tabular: tabular,
  );

  static TextStyle callout(
    BuildContext context, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    bool tabular = false,
  }) => _role(
    context,
    size: 16,
    leading: 21,
    weight: weight,
    letterSpacing: -0.25,
    color: color,
    tabular: tabular,
  );

  static TextStyle subhead(
    BuildContext context, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    bool tabular = false,
  }) => _role(
    context,
    size: 15,
    leading: 20,
    weight: weight,
    letterSpacing: -0.18,
    color: color,
    tabular: tabular,
  );

  static TextStyle footnote(
    BuildContext context, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    bool tabular = false,
  }) => _role(
    context,
    size: 13,
    leading: 18,
    weight: weight,
    letterSpacing: -0.05,
    color: color ?? context.appleColors.secondaryLabel,
    tabular: tabular,
  );

  static TextStyle caption1(
    BuildContext context, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    bool tabular = false,
  }) => _role(
    context,
    size: 12,
    leading: 16,
    weight: weight,
    letterSpacing: 0.0,
    color: color ?? context.appleColors.secondaryLabel,
    tabular: tabular,
  );

  static TextStyle caption2(
    BuildContext context, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    bool tabular = false,
  }) => _role(
    context,
    size: 11,
    leading: 13,
    weight: weight,
    letterSpacing: 0.05,
    color: color ?? context.appleColors.secondaryLabel,
    tabular: tabular,
  );
}
