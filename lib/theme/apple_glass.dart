import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:spotiflac/theme/app_tokens.dart';
import 'package:spotiflac/theme/spotiflac_theme.dart';
import 'package:spotiflac/widgets/spotiflac_squircle_border.dart';

/// 3-tier thermal / clarity material budgeting per `APPLE_MUSIC_DNA.md`.
enum AppleGlassTier { regular, tinted, solid }

/// Rendering mode resolved for a `GlassSurface` frame.
enum AppleGlassRenderMode { shaderLens, plainBlur, solid }

/// Semantic role of a floating glass surface.
enum GlassSurfaceKind { navigation, control, panel, sheet, menu }

/// Liquid Glass variant (`regular` for tab/mini-player chrome, `clear` over
/// full-bleed artwork or active drag lens).
enum AppleGlassVariant { regular, clear }

/// Resolved visual properties for a glass surface, computed strictly from
/// `lib/theme/` tokens and system accessibility flags.
@immutable
class AppleGlassSpec {
  const AppleGlassSpec({
    required this.tier,
    required this.renderMode,
    required this.fillColor,
    required this.blurFilter,
    required this.blurSigma,
    required this.hairlineColor,
    required this.showRim,
    required this.emphasizedRim,
    required this.shadows,
    required this.rimColors,
    required this.rimStrokeWidth,
    required this.hairlineStrokeWidth,
  });

  final AppleGlassTier tier;
  final AppleGlassRenderMode renderMode;
  final Color fillColor;
  final ui.ImageFilter? blurFilter;
  final double blurSigma;
  final Color hairlineColor;
  final bool showRim;
  final bool emphasizedRim;
  final List<BoxShadow>? shadows;
  final List<Color> rimColors;
  final double rimStrokeWidth;
  final double hairlineStrokeWidth;
}

/// Reusable Liquid Glass material recipes, quantized blur filters, directional
/// specular rims, scroll-edge frost gradients, and `plus-lighter` vibrancy.
abstract final class AppleGlass {
  /// Quantized shared Gaussian filters (`bounds: null` inside `BackdropGroup`
  /// so Impeller batches non-overlapping glass regions without shader churn).
  static final List<ui.ImageFilter> quantizedBlurs = <ui.ImageFilter>[
    for (final sigma in AppleGlassMetrics.quantizedBlurSigmas)
      ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
  ];

  /// ColorMatrix saturation boost (`1.6-1.8x` [ESTIMATE]) matching Apple's
  /// Liquid Glass chromatic lift without per-frame fragment shaders.
  static ui.ColorFilter saturationFilter([
    double s = AppleGlassMetrics.regularSaturation,
  ]) {
    final inv = 1.0 - s;
    const rw = 0.2126;
    const gw = 0.7152;
    const bw = 0.0722;
    final r = inv * rw;
    final g = inv * gw;
    final b = inv * bw;
    return ui.ColorFilter.matrix(<double>[
      r + s,
      g,
      b,
      0,
      0,
      r,
      g + s,
      b,
      0,
      0,
      r,
      g,
      b + s,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ]);
  }

  /// Resolves the 3-tier fallback ladder from `glassClarity`, high contrast /
  /// reduce transparency, and explicit blur support.
  static AppleGlassTier resolveTier(
    BuildContext context, {
    double? clarityOverride,
    bool blurEnabled = true,
  }) {
    final highContrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final clarity = clarityOverride ?? SpotiFLACTheme.glassClarityOf(context);
    if (!blurEnabled ||
        highContrast ||
        clarity <= AppleGlassMetrics.solidClarityFloor) {
      return AppleGlassTier.solid;
    }
    if (clarity < 0.65) return AppleGlassTier.tinted;
    return AppleGlassTier.regular;
  }

  /// Quantized blur index mapped from clarity and glass quality tier.
  static int quantizedBlurIndex({
    required double clarity,
    required bool frostedOnly,
  }) {
    if (frostedOnly) return 1;
    if (clarity >= 0.9) return 0;
    if (clarity >= 0.6) return 2;
    return 3;
  }

  /// Blur sigma for fallback/direct callers.
  static double blurSigmaFor(
    AppleGlassTier tier, {
    AppleGlassVariant variant = AppleGlassVariant.regular,
  }) {
    return switch (tier) {
      AppleGlassTier.solid => 0.0,
      AppleGlassTier.tinted => AppleGlassMetrics.clearBlurSigma,
      AppleGlassTier.regular =>
        variant == AppleGlassVariant.clear
            ? AppleGlassMetrics.clearBlurSigma
            : AppleGlassMetrics.regularBlurSigma,
    };
  }

  /// Semi-transparent material tint fill (`Color` alpha, zero `Opacity` layer)
  /// tuned for readability in both Light and Dark themes.
  static Color tintColor(
    BuildContext context, {
    required AppleGlassTier tier,
    AppleGlassVariant variant = AppleGlassVariant.regular,
  }) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final apple = context.appleColors;
    if (tier == AppleGlassTier.solid) {
      return apple.secondarySystemBackground;
    }
    if (tier == AppleGlassTier.tinted) {
      return dark ? const Color(0xC71C1C1E) : const Color(0xC7FFFFFF);
    }
    if (variant == AppleGlassVariant.clear) {
      return dark
          ? AppleGlassMetrics.darkClearTint
          : AppleGlassMetrics.lightClearTint;
    }
    return dark
        ? AppleGlassMetrics.darkRegularTint
        : AppleGlassMetrics.lightRegularTint;
  }

  /// Resolves the full visual recipe for a glass panel, including tint, blur,
  /// thin directional rim, soft shadow, and fallback mode.
  static AppleGlassSpec resolveSpec(
    BuildContext context, {
    required bool blurEnabled,
    required bool liquidCapable,
    required bool contrastBlocked,
    required bool samplesBackdrop,
    required bool insideGlass,
    required bool firstInGroup,
    required bool lastInGroup,
    bool strongTint = false,
    double? tintOpacity,
    Color? tintColor,
    bool highlightBorder = false,
    double highlightIntensity = 1.0,
    double glassProgress = 1.0,
    bool includeShadow = true,
    bool allowShaderLens = false,
    AppleGlassVariant variant = AppleGlassVariant.regular,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final apple = context.appleColors;
    final dark = scheme.brightness == Brightness.dark;
    final clarity = SpotiFLACTheme.glassClarityOf(context);
    final outlines = SpotiFLACTheme.glassOutlinesOf(context);
    final reveal = glassProgress.clamp(0.0, 1.0);
    final translucent =
        reveal > 0 && blurEnabled && clarity > 0 && !contrastBlocked;

    final artworkTint = Theme.of(
      context,
    ).extension<SpotiFLACTheme>()?.chromeSurface;
    var tintSource =
        tintColor ?? (dark ? scheme.surfaceContainerHigh : Colors.white);
    var opacity = tintOpacity ?? (strongTint ? 0.80 : 0.60);
    if (tintColor == null && artworkTint != null) {
      final hsl = HSLColor.fromColor(scheme.surfaceContainerHigh);
      final coverTint = hsl
          .withSaturation((hsl.saturation * 1.6).clamp(0, 1))
          .toColor();
      tintSource = dark
          ? coverTint
          : Color.lerp(Colors.white, coverTint, 0.15)!;
      opacity = opacity.clamp(0.60, 1.0);
    }

    var baseTint = tintSource.withValues(
      alpha: dark ? opacity * 0.82 : (opacity * 0.88).clamp(0.50, 1.0),
    );
    if (dark) {
      baseTint = Color.alphaBlend(
        baseTint,
        Colors.black.withValues(alpha: 0.35),
      );
    }

    final tintStrength = (1 - clarity) * (1 - clarity);
    final resolvedTint = translucent
        ? Color.alphaBlend(
            scheme.surfaceContainerHigh.withValues(alpha: tintStrength),
            baseTint,
          )
        : scheme.surfaceContainerHigh;

    final blurThreshold = !liquidCapable ? 0.5 : 0.2;
    final shouldSampleBackdrop =
        translucent &&
        samplesBackdrop &&
        !insideGlass &&
        clarity > blurThreshold;
    final useShader =
        shouldSampleBackdrop &&
        allowShaderLens &&
        firstInGroup &&
        lastInGroup &&
        liquidCapable &&
        ui.ImageFilter.isShaderFilterSupported;

    final filterIdx = quantizedBlurIndex(
      clarity: clarity,
      frostedOnly: !liquidCapable,
    );
    final sigma = shouldSampleBackdrop
        ? AppleGlassMetrics.quantizedBlurSigmas[filterIdx]
        : 0.0;
    final filter = shouldSampleBackdrop ? quantizedBlurs[filterIdx] : null;

    final clearFill = (dark ? apple.systemGray : apple.systemBackground)
        .withValues(alpha: dark ? 0.17 : 0.46);
    final activeClearMix = useShader && !strongTint
        ? (variant == AppleGlassVariant.clear
              ? 0.55
              : ((clarity - 0.2) / 0.8).clamp(0.0, 1.0))
        : (variant == AppleGlassVariant.clear && !strongTint ? 0.45 : 0.0);
    final blendedTranslucent = Color.lerp(
      resolvedTint,
      clearFill,
      activeClearMix,
    )!;
    final fillColor = Color.lerp(
      scheme.surfaceContainerHigh,
      blendedTranslucent,
      reveal,
    )!;

    final tier = !shouldSampleBackdrop
        ? AppleGlassTier.solid
        : (clarity < 0.65 ? AppleGlassTier.tinted : AppleGlassTier.regular);
    final mode = !shouldSampleBackdrop
        ? AppleGlassRenderMode.solid
        : (useShader
              ? AppleGlassRenderMode.shaderLens
              : AppleGlassRenderMode.plainBlur);

    final shadows = includeShadow && !insideGlass && firstInGroup && lastInGroup
        ? <BoxShadow>[
            BoxShadow(
              color: Color.fromRGBO(
                0,
                0,
                0,
                dark
                    ? AppleGlassMetrics.shadowAlphaDark
                    : AppleGlassMetrics.shadowAlphaLight,
              ),
              blurRadius: AppleGlassMetrics.floatingShadowBlur,
              blurStyle: BlurStyle.outer,
              offset: AppleGlassMetrics.floatingShadowOffset,
            ),
          ]
        : null;

    final rimColors =
        (dark
                ? AppleGlassMetrics.rimColorsDark
                : AppleGlassMetrics.rimColorsLight)
            .map(
              (c) => c.withValues(
                alpha: c.a * highlightIntensity * (highlightBorder ? 1.15 : 1),
              ),
            )
            .toList(growable: false);

    return AppleGlassSpec(
      tier: tier,
      renderMode: mode,
      fillColor: fillColor,
      blurFilter: filter,
      blurSigma: sigma,
      hairlineColor: dark
          ? AppleGlassMetrics.outerHairlineDark
          : AppleGlassMetrics.outerHairlineLight,
      showRim: outlines && translucent && (!useShader || highlightBorder),
      emphasizedRim: highlightBorder,
      shadows: shadows,
      rimColors: rimColors,
      rimStrokeWidth: highlightBorder
          ? AppleGlassMetrics.rimStrokeWidth
          : AppleGlassMetrics.rimSubtleStrokeWidth,
      hairlineStrokeWidth: AppleGlassMetrics.hairlineStrokeWidth,
    );
  }

  /// Ambient drop shadow placed outside a `ClipRSuperellipse`.
  static List<BoxShadow> ambientShadow(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return [
      BoxShadow(
        offset: AppleGlassMetrics.floatingShadowOffset,
        blurRadius: AppleGlassMetrics.floatingShadowBlur,
        blurStyle: BlurStyle.outer,
        color: Color.fromRGBO(
          0,
          0,
          0,
          dark
              ? AppleGlassMetrics.shadowAlphaDark
              : AppleGlassMetrics.shadowAlphaLight,
        ),
      ),
    ];
  }

  /// Directional specular rim + outer `0.5 dp` contact hairline painter.
  static CustomPainter rimPainter({
    required BorderRadius borderRadius,
    required Color hairlineColor,
    required bool showRim,
    required bool firstInGroup,
    required bool lastInGroup,
    required bool smoothCorners,
    required List<Color> rimColors,
    double rimStrokeWidth = AppleGlassMetrics.rimSubtleStrokeWidth,
    double hairlineStrokeWidth = AppleGlassMetrics.hairlineStrokeWidth,
  }) => _AppleGlassRimPainter(
    borderRadius: borderRadius,
    hairlineColor: hairlineColor,
    showRim: showRim,
    firstInGroup: firstInGroup,
    lastInGroup: lastInGroup,
    smoothCorners: smoothCorners,
    rimColors: rimColors,
    rimStrokeWidth: rimStrokeWidth,
    hairlineStrokeWidth: hairlineStrokeWidth,
  );

  /// Directional specular rim painter (`1.0-1.25 dp` [ESTIMATE]) + `0.5 dp`
  /// outer dark hairline. Prefer over flat 1 dp uniform borders.
  static CustomPainter specularRimPainter(
    BuildContext context, {
    required BorderRadius borderRadius,
    bool showRim = true,
  }) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return _AppleGlassRimPainter(
      borderRadius: borderRadius,
      hairlineColor: dark
          ? AppleGlassMetrics.outerHairlineDark
          : AppleGlassMetrics.outerHairlineLight,
      showRim: showRim && SpotiFLACTheme.glassOutlinesOf(context),
      firstInGroup: true,
      lastInGroup: true,
      smoothCorners: false,
      rimColors: dark
          ? AppleGlassMetrics.rimColorsDark
          : AppleGlassMetrics.rimColorsLight,
      rimStrokeWidth: AppleGlassMetrics.rimStrokeWidth,
      hairlineStrokeWidth: AppleGlassMetrics.hairlineStrokeWidth,
    );
  }

  /// Convenience surface helper delegating directly to the grouped
  /// `BackdropFilter.grouped` + theme recipe without nested glass.
  static Widget surface(
    BuildContext context, {
    required BorderRadius borderRadius,
    required Widget child,
    AppleGlassVariant variant = AppleGlassVariant.regular,
    double? clarityOverride,
    bool brightUnderlying = false,
    bool includeShadow = true,
    ui.ImageFilter? sharedFilter,
  }) {
    final spec = resolveSpec(
      context,
      blurEnabled: clarityOverride == null || clarityOverride > 0.15,
      liquidCapable: variant == AppleGlassVariant.regular,
      contrastBlocked: MediaQuery.maybeHighContrastOf(context) ?? false,
      samplesBackdrop: true,
      insideGlass: false,
      firstInGroup: true,
      lastInGroup: true,
      includeShadow: includeShadow,
      variant: variant,
    );
    final filter = sharedFilter ?? spec.blurFilter;
    Widget inner = ColoredBox(
      color: spec.fillColor,
      child: brightUnderlying && variant == AppleGlassVariant.clear
          ? ColoredBox(color: AppleGlassMetrics.brightCoverScrim, child: child)
          : child,
    );
    if (filter != null) {
      inner = BackdropFilter.grouped(filter: filter, child: inner);
    }
    return DecoratedBox(
      decoration: ShapeDecoration(
        shadows: spec.shadows,
        shape: RoundedSuperellipseBorder(borderRadius: borderRadius),
      ),
      child: ClipRSuperellipse(
        borderRadius: borderRadius,
        child: CustomPaint(
          foregroundPainter: rimPainter(
            borderRadius: borderRadius,
            hairlineColor: spec.hairlineColor,
            showRim: spec.showRim,
            firstInGroup: true,
            lastInGroup: true,
            smoothCorners: true,
            rimColors: spec.rimColors,
            rimStrokeWidth: spec.rimStrokeWidth,
            hairlineStrokeWidth: spec.hairlineStrokeWidth,
          ),
          child: inner,
        ),
      ),
    );
  }

  /// Scroll-edge frost gradient directly behind top/bottom floating chrome
  /// (`30-48 dp` [ESTIMATE], fading canvas into transparent without a border).
  static BoxDecoration scrollEdgeFrostDecoration(
    BuildContext context, {
    required bool top,
  }) {
    final bg = context.appleColors.systemBackground;
    return BoxDecoration(
      gradient: LinearGradient(
        begin: top ? Alignment.topCenter : Alignment.bottomCenter,
        end: top ? Alignment.bottomCenter : Alignment.topCenter,
        colors: [
          bg.withValues(alpha: 0.92),
          bg.withValues(alpha: 0.64),
          bg.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.45, 1.0],
      ),
    );
  }

  /// Secondary `plus-lighter` (`BlendMode.plus`) color helper (`0.35-0.55`
  /// alpha [ESTIMATE]) for dark/artwork backdrops.
  static Paint vibrancyPaint({double alpha = 0.45}) => Paint()
    ..color = Color.fromRGBO(255, 255, 255, alpha.clamp(0.35, 0.55))
    ..blendMode = BlendMode.plus;
}

class _AppleGlassRimPainter extends CustomPainter {
  const _AppleGlassRimPainter({
    required this.borderRadius,
    required this.hairlineColor,
    required this.showRim,
    required this.firstInGroup,
    required this.lastInGroup,
    required this.smoothCorners,
    required this.rimColors,
    required this.rimStrokeWidth,
    required this.hairlineStrokeWidth,
  });

  final BorderRadius borderRadius;
  final Color hairlineColor;
  final bool showRim;
  final bool firstInGroup;
  final bool lastInGroup;
  final bool smoothCorners;
  final List<Color> rimColors;
  final double rimStrokeWidth;
  final double hairlineStrokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    final outline = borderRadius.toRRect(
      Rect.fromLTRB(
        0,
        firstInGroup ? 0 : -2,
        size.width,
        lastInGroup ? size.height : size.height + 2,
      ),
    );

    final clipEdges = !firstInGroup || !lastInGroup;
    if (clipEdges) {
      canvas.save();
      canvas.clipRect(bounds);
    }

    void stroke(double inset, Paint paint) {
      if (smoothCorners) {
        canvas.drawPath(
          SpotiFLACSquircleBorder(
            (borderRadius.topLeft.x - inset).clamp(0, double.infinity),
          ).getOuterPath(bounds.deflate(inset)),
          paint,
        );
      } else {
        canvas.drawRRect(outline.deflate(inset), paint);
      }
    }

    stroke(
      hairlineStrokeWidth / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = hairlineStrokeWidth
        ..color = hairlineColor,
    );

    if (showRim && rimColors.length >= 3) {
      stroke(
        0.75,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = rimStrokeWidth
          ..shader = ui.Gradient.linear(
            Offset.zero,
            Offset(size.width, size.height),
            rimColors,
            const [0.0, 0.5, 1.0],
          ),
      );
    }
    if (clipEdges) canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AppleGlassRimPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.hairlineColor != hairlineColor ||
      oldDelegate.showRim != showRim ||
      oldDelegate.firstInGroup != firstInGroup ||
      oldDelegate.lastInGroup != lastInGroup ||
      oldDelegate.smoothCorners != smoothCorners ||
      oldDelegate.rimColors != rimColors ||
      oldDelegate.rimStrokeWidth != rimStrokeWidth ||
      oldDelegate.hairlineStrokeWidth != hairlineStrokeWidth;
}
