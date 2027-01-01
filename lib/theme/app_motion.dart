import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:spotiflac/theme/material_expressive.dart';
import 'package:spotiflac/theme/spotiflac_theme.dart';

/// A duration and curve pair for implicit animations.
@immutable
class AppMotionSpec {
  const AppMotionSpec(this.duration, this.curve);

  final Duration duration;
  final Curve curve;
}

/// A [Curve] that follows an [M3ESpring] released from rest at 0 toward 1.
///
/// [duration] is the spring's settling time, so implicit animations driven by
/// this curve end exactly when the physical motion does.
class SpringCurve extends Curve {
  SpringCurve(M3ESpring spring)
    : this._(SpringSimulation(spring.toDescription(), 0, 1, 0));

  SpringCurve.spring(SpringDescription description)
    : this._(SpringSimulation(description, 0, 1, 0));

  SpringCurve._(this._simulation) : duration = _settleTime(_simulation);

  final SpringSimulation _simulation;
  final Duration duration;

  static Duration _settleTime(SpringSimulation simulation) {
    const step = 1 / 1000;
    var settledSince = 0.0;
    for (var t = 0.0; t < 2; t += step) {
      final settled =
          (simulation.x(t) - 1).abs() < 0.002 && simulation.dx(t).abs() < 0.02;
      if (!settled) {
        settledSince = t + step;
      } else if (t - settledSince >= 0.05) {
        break;
      }
    }
    return Duration(microseconds: (settledSince * 1e6).round());
  }

  @override
  double transformInternal(double t) =>
      _simulation.x(t * duration.inMicroseconds / 1e6);
}

/// Material 3 Expressive and Apple Music spring motion tokens.
///
/// Spatial springs (position, size, scale) overshoot slightly; effects
/// springs (opacity, color) settle without overshoot. Always respects
/// `MediaQuery.disableAnimationsOf(context)`.
abstract final class AppMotion {
  /// Press feedback shrink scale and quick press-in duration.
  static const double buttonPressScaleFactor = 0.96;
  static const Duration buttonPressDownDuration = Duration(milliseconds: 60);

  /// Pause/play artwork scale targets.
  static const double artworkPausedScaleFull = 0.73;
  static const double artworkPausedScaleMini = 0.90;

  /// Interactive Mini Player <-> Now Playing gesture thresholds.
  static const double playerExpandProgressThreshold = 0.25;
  static const double playerExpandVelocityThreshold = 0.9;
  static const double playerDismissProgressThreshold = 0.70;
  static const double playerDismissVelocityThreshold = 1.0;

  /// Canonical spring descriptions used by interactive `SpringSimulation`
  /// controllers (Mini Player drag expansion, route settle, gestures).
  static final SpringDescription smoothSpring =
      SpringDescription.withDurationAndBounce(
        duration: const Duration(milliseconds: 500),
        bounce: 0.0,
      );
  static final SpringDescription snappySpring =
      SpringDescription.withDurationAndBounce(
        duration: const Duration(milliseconds: 500),
        bounce: 0.15,
      );
  static final SpringDescription bouncySpring =
      SpringDescription.withDurationAndBounce(
        duration: const Duration(milliseconds: 500),
        bounce: 0.30,
      );
  static final SpringDescription interactiveSpring =
      SpringDescription.withDurationAndBounce(
        duration: const Duration(milliseconds: 150),
        bounce: 0.14,
      );
  static final SpringDescription microTapSpring =
      SpringDescription.withDurationAndBounce(
        duration: const Duration(milliseconds: 300),
        bounce: 0.10,
      );
  static final SpringDescription playerZoomSpring =
      SpringDescription.withDurationAndBounce(
        duration: const Duration(milliseconds: 450),
        bounce: 0.0,
      );

  static final _spatialFast = SpringCurve(M3EMotion.expressiveSpatialFast);
  static final _spatialDefault = SpringCurve(
    M3EMotion.expressiveSpatialDefault,
  );
  static final _spatialSlow = SpringCurve(M3EMotion.expressiveSpatialSlow);
  static final _effectsFast = SpringCurve(M3EMotion.effectsFast);
  static final _effectsDefault = SpringCurve(M3EMotion.effectsDefault);

  static final _appleSmooth = SpringCurve.spring(smoothSpring);
  static final _appleSnappy = SpringCurve.spring(snappySpring);
  static final _appleBouncy = SpringCurve.spring(bouncySpring);
  static final _appleInteractive = SpringCurve.spring(interactiveSpring);
  static final _appleMicroTap = SpringCurve.spring(microTapSpring);
  static final _applePlayerZoom = SpringCurve.spring(playerZoomSpring);

  // [ESTIMATE] 190ms opacity crossfade when Reduce Motion is enabled.
  static const AppMotionSpec reduceMotionFade = AppMotionSpec(
    Duration(milliseconds: 190),
    Curves.easeOut,
  );

  static AppMotionSpec _spec(SpringCurve curve) =>
      AppMotionSpec(curve.duration, curve);

  static AppMotionSpec _appleSpec(BuildContext context, SpringCurve curve) =>
      MediaQuery.disableAnimationsOf(context) ? reduceMotionFade : _spec(curve);

  static AppMotionSpec appleSmooth(BuildContext context) =>
      _appleSpec(context, _appleSmooth);

  static AppMotionSpec appleSnappy(BuildContext context) =>
      _appleSpec(context, _appleSnappy);

  static AppMotionSpec appleBouncy(BuildContext context) =>
      _appleSpec(context, _appleBouncy);

  static AppMotionSpec appleInteractive(BuildContext context) =>
      _appleSpec(context, _appleInteractive);

  static AppMotionSpec appleMicroTap(BuildContext context) =>
      _appleSpec(context, _appleMicroTap);

  static AppMotionSpec applePlayerZoom(BuildContext context) =>
      _appleSpec(context, _applePlayerZoom);

  /// Motion spec for artwork scale-down on pause and scale-up on play.
  static AppMotionSpec artworkPlaybackSpec(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return const AppMotionSpec(Duration.zero, Curves.linear);
    }
    if (context.isSpotiFLAC) return _spec(_appleBouncy);
    return spatialSlow(
      context,
      AppMotionSpec(_appleBouncy.duration, _appleBouncy),
    );
  }

  /// Fast spatial spring for small components: chips, checks, buttons.
  static AppMotionSpec spatialFast(
    BuildContext context,
    AppMotionSpec fallback,
  ) => materialExpressiveEnabled(context) ? _spec(_spatialFast) : fallback;

  /// Default spatial spring for list items, panels and content changes.
  static AppMotionSpec spatial(BuildContext context, AppMotionSpec fallback) =>
      materialExpressiveEnabled(context) ? _spec(_spatialDefault) : fallback;

  /// Slow spatial spring for full-screen surfaces such as the player.
  static AppMotionSpec spatialSlow(
    BuildContext context,
    AppMotionSpec fallback,
  ) => materialExpressiveEnabled(context) ? _spec(_spatialSlow) : fallback;

  /// Fast effects spring for opacity and color.
  static AppMotionSpec effectsFast(
    BuildContext context,
    AppMotionSpec fallback,
  ) => materialExpressiveEnabled(context) ? _spec(_effectsFast) : fallback;

  /// Default effects spring for opacity and color.
  static AppMotionSpec effects(BuildContext context, AppMotionSpec fallback) =>
      materialExpressiveEnabled(context) ? _spec(_effectsDefault) : fallback;

  /// Entrance for sheets and menus. Both Material Expressive and SpotiFLAC use
  /// spring curves, collapsing to a short fade when animations are disabled.
  static AnimationStyle? surfaceEntrance(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return const AnimationStyle(
        duration: Duration(milliseconds: 190),
        curve: Curves.easeOut,
        reverseDuration: Duration(milliseconds: 150),
      );
    }
    if (materialExpressiveEnabled(context)) {
      return AnimationStyle(
        duration: _spatialSlow.duration,
        curve: _spatialSlow,
        reverseDuration: const Duration(milliseconds: 220),
      );
    }
    if (context.isSpotiFLAC) {
      return AnimationStyle(
        duration: _appleSmooth.duration,
        curve: _appleSmooth,
        reverseDuration: const Duration(milliseconds: 220),
      );
    }
    return null;
  }
}

/// Crisp, zero-overdraw page transition for pushed Android routes.
///
/// Replaces `FadeForwardsPageTransitionsBuilder` while preserving correct
/// modal-before-page Android back order, Reduce Motion compliance, and avoiding
/// expensive full-screen opacity `saveLayer`s over Liquid Glass routes.
class SpringPageTransitionsBuilder extends PageTransitionsBuilder {
  const SpringPageTransitionsBuilder();

  static const Curve _pushCurve = Cubic(0.20, 0.90, 0.20, 1.0);

  @override
  Duration get transitionDuration => const Duration(milliseconds: 340);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 280);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: Curves.easeOut,
          reverseCurve: Curves.easeIn,
        ),
        child: child,
      );
    }
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final slideIn = animation.drive(
      Tween<Offset>(
        begin: Offset(isRtl ? -1.0 : 1.0, 0),
        end: Offset.zero,
      ).chain(CurveTween(curve: _pushCurve)),
    );
    final secondarySlide = secondaryAnimation.drive(
      Tween<Offset>(
        begin: Offset.zero,
        end: Offset(isRtl ? 0.22 : -0.22, 0),
      ).chain(CurveTween(curve: _pushCurve)),
    );
    final wrappedChild = RepaintBoundary(child: child);
    final page = route.opaque
        ? wrappedChild
        : FadeTransition(
            opacity: animation.drive(
              CurveTween(curve: const Interval(0.0, 0.45, curve: Curves.easeOut)),
            ),
            child: wrappedChild,
          );
    return SlideTransition(
      position: secondarySlide,
      child: SlideTransition(position: slideIn, child: page),
    );
  }
}
