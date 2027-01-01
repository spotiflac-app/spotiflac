import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import 'package:spotiflac/providers/runtime_profile_provider.dart';
import 'package:spotiflac/theme/apple_glass.dart';
import 'package:spotiflac/theme/spotiflac_theme.dart';
import 'package:spotiflac/widgets/spotiflac_liquid_backdrop.dart';
import 'package:spotiflac/widgets/spotiflac_squircle_border.dart';

/// Reusable Liquid Glass surface for floating controls: tab bar, mini player,
/// top bar circular buttons, sheets, and context/popup menus.
///
/// Never use on scrollable lists or content rows. Nested [GlassSurface]
/// widgets automatically suppress inner backdrop sampling and shadows ("no glass
/// on glass"), and accessibility modes (Reduce Transparency / High Contrast /
/// flat clarity) fall back cleanly to plain blur or a solid elevated surface.
class GlassSurface extends ConsumerWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.radius = 28,
    this.firstInGroup = true,
    this.lastInGroup = true,
    this.strongTint = false,
    this.tintOpacity,
    this.tintColor,
    this.blurEnabled = true,
    this.samplesBackdrop = true,
    this.highlightBorder = false,
    this.smoothCorners = false,
    this.includeShadow = true,
    this.refractionDepth = 0.30,
    this.highlightIntensity = 1.0,
    this.glassProgress = 1.0,
    this.allowShaderLens = false,
    this.variant = AppleGlassVariant.regular,
    this.composedOverlay = false,
  });

  /// Floating circular top-bar button surface.
  const GlassSurface.button({
    super.key,
    required this.child,
    this.radius = 22,
    this.tintOpacity,
    this.tintColor,
    this.blurEnabled = true,
    this.highlightBorder = false,
    this.includeShadow = true,
    this.variant = AppleGlassVariant.regular,
  }) : firstInGroup = true,
       lastInGroup = true,
       strongTint = false,
       samplesBackdrop = true,
       smoothCorners = false,
       refractionDepth = 0.30,
       highlightIntensity = 1.0,
       glassProgress = 1.0,
       allowShaderLens = false,
       composedOverlay = false;

  /// Floating overlay host for sheets and menus.
  const GlassSurface.overlay({
    super.key,
    required this.child,
    this.radius = 32,
    this.firstInGroup = true,
    this.lastInGroup = true,
    this.tintOpacity = 0.78,
    this.tintColor,
    this.blurEnabled = true,
    this.highlightBorder = false,
    this.smoothCorners = false,
    this.includeShadow = true,
    this.refractionDepth = 0.30,
    this.highlightIntensity = 1.0,
    this.glassProgress = 1.0,
    this.allowShaderLens = false,
    this.variant = AppleGlassVariant.regular,
  }) : strongTint = true,
       samplesBackdrop = true,
       composedOverlay = true;

  final Widget child;
  final double radius;
  final bool firstInGroup;
  final bool lastInGroup;
  final bool strongTint;
  final double? tintOpacity;
  final Color? tintColor;
  final bool blurEnabled;
  final bool samplesBackdrop;
  final bool highlightBorder;
  final bool smoothCorners;
  final bool includeShadow;
  final double refractionDepth;
  final double highlightIntensity;
  final double glassProgress;
  final bool allowShaderLens;
  final AppleGlassVariant variant;
  final bool composedOverlay;

  /// True when an ancestor already provides a floating glass backdrop.
  static bool isNested(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GlassNestingScope>() != null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clarity = SpotiFLACTheme.glassClarityOf(context);
    final level = ref.watch(spotiflacGlassLevelProvider);
    final effectiveBlurEnabled =
        blurEnabled &&
        level != SpotiFLACGlassLevel.flat &&
        ref.watch(spotiflacBlurEnabledProvider);
    final contrastBlocked = ref.watch(
      spotiflacGlassContrastBlockedProvider(MediaQuery.highContrastOf(context)),
    );
    final insideGlass = isNested(context);

    final spec = AppleGlass.resolveSpec(
      context,
      blurEnabled: effectiveBlurEnabled,
      liquidCapable: level == SpotiFLACGlassLevel.liquid,
      contrastBlocked: contrastBlocked,
      samplesBackdrop: samplesBackdrop,
      insideGlass: insideGlass,
      firstInGroup: firstInGroup,
      lastInGroup: lastInGroup,
      strongTint: strongTint,
      tintOpacity: tintOpacity,
      tintColor: tintColor,
      highlightBorder: highlightBorder,
      highlightIntensity: highlightIntensity,
      glassProgress: glassProgress,
      includeShadow: includeShadow,
      allowShaderLens: allowShaderLens,
      variant: variant,
    );

    final shape = BorderRadius.vertical(
      top: firstInGroup ? Radius.circular(radius) : Radius.zero,
      bottom: lastInGroup ? Radius.circular(radius) : Radius.zero,
    );
    final squircle = smoothCorners && firstInGroup && lastInGroup;

    final innerContent = composedOverlay
        ? Material(type: MaterialType.transparency, child: child)
        : child;

    final surface = DecoratedBox(
      decoration: squircle
          ? ShapeDecoration(
              color: spec.fillColor,
              shape: SpotiFLACSquircleBorder(radius),
            )
          : BoxDecoration(color: spec.fillColor, borderRadius: shape),
      child: _GlassNestingScope(child: innerContent),
    );

    final backdrop = switch (spec.renderMode) {
      AppleGlassRenderMode.shaderLens => SpotiFLACLiquidBackdrop(
        borderRadius: shape,
        clarity: clarity,
        blurSigma: spec.blurSigma,
        refractionDepth: refractionDepth * glassProgress.clamp(0.0, 1.0),
        smoothCorners: squircle,
        highlightIntensity: highlightIntensity * glassProgress.clamp(0.0, 1.0),
        child: surface,
      ),
      AppleGlassRenderMode.plainBlur when spec.blurFilter != null =>
        BackdropFilter.grouped(filter: spec.blurFilter!, child: surface),
      _ => surface,
    };

    final clipped = squircle
        ? ClipPath.shape(
            shape: SpotiFLACSquircleBorder(radius),
            child: backdrop,
          )
        : ClipRRect(borderRadius: shape, child: backdrop);

    final rimmed = CustomPaint(
      foregroundPainter: SpotiFLACTheme.glassOutlinesOf(context)
          ? AppleGlass.rimPainter(
              borderRadius: shape,
              hairlineColor: spec.hairlineColor,
              showRim: spec.showRim,
              firstInGroup: firstInGroup,
              lastInGroup: lastInGroup,
              smoothCorners: squircle,
              rimColors: spec.rimColors,
              rimStrokeWidth: spec.rimStrokeWidth,
              hairlineStrokeWidth: spec.hairlineStrokeWidth,
            )
          : null,
      child: clipped,
    );

    final wrapped = DecoratedBox(
      decoration: squircle
          ? ShapeDecoration(
              shape: SpotiFLACSquircleBorder(radius),
              shadows: spec.shadows,
            )
          : BoxDecoration(borderRadius: shape, boxShadow: spec.shadows),
      child: rimmed,
    );

    if (!composedOverlay) return wrapped;
    return spec.renderMode == AppleGlassRenderMode.shaderLens
        ? LiquidGlassBatch(child: wrapped)
        : BackdropGroup(child: wrapped);
  }
}

class _GlassNestingScope extends InheritedWidget {
  const _GlassNestingScope({required super.child});

  @override
  bool updateShouldNotify(_GlassNestingScope oldWidget) => false;
}
