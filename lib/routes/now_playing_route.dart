import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:spotiflac/services/app_orientation.dart';
import 'package:spotiflac/theme/app_motion.dart';
import 'package:spotiflac/theme/spotiflac_theme.dart';

/// Hero tag shared by the mini player artwork and the full player artwork so
/// the cover visually expands when the player opens.
const kNowPlayingArtworkHeroTag = 'now-playing-artwork';

/// Slide-up route for the full player. Supports live drag-to-dismiss and
/// interruptible velocity-preserving spring settling via [AppMotion].
class NowPlayingRoute extends PageRoute<void> {
  NowPlayingRoute({
    required this.child,
    this.miniPlayerGeometry,
    this.initialValue = 0.0,
  }) : super(
         fullscreenDialog: true,
         settings: const RouteSettings(name: fullPlayerRouteName),
       );

  final Widget child;

  /// Starting route progress (`1.0` when handed off after interactive drag-up).
  final double initialValue;

  /// Read at dismissal so rotation and collapsing navigation cannot leave a
  /// stale destination from when the player was opened.
  final ({Rect surface, Rect artwork})? Function()? miniPlayerGeometry;
  ({Rect bounds, Widget child, bool fullBleed})? Function()? readArtwork;

  bool get hasDismissArtwork => _dismissArtwork != null;
  ({Rect surface, Rect artwork})? _dismissTarget;
  ({Rect bounds, Widget child, bool fullBleed})? _dismissArtwork;
  Rect? _dismissStart;
  double _dismissStartValue = 1;

  bool _interactiveTransition = false;
  int _dragGeneration = 0;

  @override
  bool get opaque => true;

  Size? _coveredOverlaySize;

  Size? get _overlaySize {
    final box = navigator?.overlay?.context.findRenderObject();
    return box is RenderBox && box.hasSize ? box.size : null;
  }

  @override
  void install() {
    super.install();
    animation!.addStatusListener((status) {
      _coveredOverlaySize = status.isCompleted ? _overlaySize : null;
    });
  }

  @override
  AnimationController createAnimationController() {
    return AnimationController(
      duration: transitionDuration,
      reverseDuration: reverseTransitionDuration,
      value: initialValue.clamp(0.0, 1.0),
      debugLabel: debugLabel,
      vsync: navigator!,
    );
  }

  @override
  TickerFuture didPush() {
    final result = super.didPush();
    final ctx = navigator?.context;
    final disableAnimations =
        ctx != null && MediaQuery.disableAnimationsOf(ctx);
    if (initialValue >= 1.0) {
      controller?.value = 1.0;
      return result;
    }
    if (!disableAnimations && controller != null) {
      final generation = _dragGeneration;
      controller!
          .animateWith(
            SpringSimulation(
              AppMotion.playerZoomSpring,
              controller!.value,
              1.0,
              0,
              tolerance: const Tolerance(distance: 1e-5, velocity: 1e-4),
            ),
          )
          .whenComplete(() {
            if (isCurrent &&
                generation == _dragGeneration &&
                !_interactiveTransition &&
                controller != null) {
              controller!.value = 1.0;
            }
          });
    }
    return result;
  }

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 450);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 350);

  void startDrag() {
    _dragGeneration++;
    controller?.stop();
    _interactiveTransition = true;
    changedInternalState();
  }

  void updateDrag(DragUpdateDetails details, double pageHeight) {
    controller?.value -= (details.primaryDelta ?? 0) / pageHeight;
  }

  void endDrag(DragEndDetails details, double pageHeight) {
    final velocity = -(details.primaryVelocity ?? 0) / pageHeight;
    final value = controller?.value ?? 1.0;
    if (-velocity > AppMotion.playerDismissVelocityThreshold ||
        (velocity <= 0 && value < AppMotion.playerDismissProgressThreshold)) {
      navigator?.pop();
    } else {
      _settleOpen(velocity: velocity.clamp(0.0, 6.0));
    }
  }

  void cancelDrag() {
    _settleOpen();
  }

  void _settleOpen({double velocity = 0.0}) {
    final generation = _dragGeneration;
    final ctx = subtreeContext;
    final reduceMotion = ctx != null && MediaQuery.disableAnimationsOf(ctx);
    if (controller == null) return;
    final TickerFuture future = reduceMotion
        ? controller!.animateTo(
            1,
            duration: AppMotion.reduceMotionFade.duration,
            curve: AppMotion.reduceMotionFade.curve,
          )
        : controller!.animateWith(
            SpringSimulation(
              AppMotion.playerZoomSpring,
              controller!.value,
              1.0,
              velocity,
              tolerance: const Tolerance(distance: 1e-5, velocity: 1e-4),
            ),
          );
    future.whenComplete(() {
      if (generation == _dragGeneration && isCurrent && controller != null) {
        controller!.value = 1.0;
      }
    });
    future.whenCompleteOrCancel(() {
      if (generation != _dragGeneration || !isCurrent) return;
      _interactiveTransition = false;
      changedInternalState();
    });
  }

  @override
  bool didPop(void result) {
    final context = subtreeContext;
    if (context != null &&
        context.isSpotiFLAC &&
        !MediaQuery.disableAnimationsOf(context) &&
        (controller?.value ?? 0) > 0) {
      final coveredSize = _coveredOverlaySize;
      final target = coveredSize == null || coveredSize == _overlaySize
          ? miniPlayerGeometry?.call()
          : null;
      if (target != null && !target.surface.isEmpty) {
        final size = MediaQuery.sizeOf(context);
        _dismissStartValue = controller!.value;
        _dismissStart = Rect.fromLTWH(
          0,
          size.height * (1 - _dismissStartValue),
          size.width,
          size.height,
        );
        _dismissTarget = target;
        _dismissArtwork = readArtwork?.call();
      }
    }
    return super.didPop(result);
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return _RouteDragRegion(route: this, child: child);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final target = _dismissTarget;
    if (target != null && _dismissStart?.size == MediaQuery.sizeOf(context)) {
      final curve = MediaQuery.disableAnimationsOf(context)
          ? Curves.easeOut
          : AppMotion.appleSmooth(context).curve;
      final progress = curve.transform(
        (1 - animation.value / _dismissStartValue).clamp(0.0, 1.0),
      );
      final bounds = Rect.lerp(_dismissStart, target.surface, progress)!;
      final size = MediaQuery.sizeOf(context);
      final cover = _dismissArtwork;
      final surfaceOpacity =
          1 - const Interval(0.15, 0.85).transform(progress);
      return Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fromRect(
            rect: bounds,
            child: RepaintBoundary(
              child: ClipRSuperellipse(
                key: const ValueKey('player-minimize-surface'),
                borderRadius: BorderRadius.circular(28 * progress),
                child: OverflowBox(
                  alignment: Alignment.topLeft,
                  minWidth: size.width,
                  maxWidth: size.width,
                  minHeight: size.height,
                  maxHeight: size.height,
                  child: Transform.scale(
                    scale: bounds.width / size.width,
                    alignment: Alignment.topLeft,
                    child: FadeTransition(
                      opacity: AlwaysStoppedAnimation(surfaceOpacity),
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (cover != null)
            Positioned.fromRect(
              rect: Rect.lerp(cover.bounds, target.artwork, progress)!,
              child: RepaintBoundary(
                child: ClipRSuperellipse(
                  key: const ValueKey('player-minimize-artwork'),
                  borderRadius: BorderRadius.circular(
                    cover.fullBleed ? 6 * progress : 12 - 6 * progress,
                  ),
                  child: cover.child,
                ),
              ),
            ),
        ],
      );
    }
    final reversing = animation.status == AnimationStatus.reverse;
    final inPlacePop =
        reversing && !_interactiveTransition && !context.isSpotiFLAC;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final slide = _interactiveTransition || reduceMotion
        ? animation
        : animation.drive(CurveTween(curve: Curves.linear));
    final position = inPlacePop || reduceMotion
        ? const AlwaysStoppedAnimation(Offset.zero)
        : slide.drive(Tween(begin: const Offset(0, 1), end: Offset.zero));
    final opacity = inPlacePop || reduceMotion
        ? animation
        : kAlwaysCompleteAnimation;
    return SlideTransition(
      position: position,
      child: FadeTransition(opacity: opacity, child: child),
    );
  }
}

/// Routes vertical drags to [NowPlayingRoute]. Scrollables inside [child]
/// still win the gesture arena, so this only fires on non-scrolling regions
/// (app bar, artwork, tab bar).
class _RouteDragRegion extends StatelessWidget {
  final NowPlayingRoute route;
  final Widget child;

  const _RouteDragRegion({required this.route, required this.child});

  @override
  Widget build(BuildContext context) {
    final pageHeight = MediaQuery.sizeOf(context).height;
    return GestureDetector(
      onVerticalDragStart: (_) => route.startDrag(),
      onVerticalDragUpdate: (details) => route.updateDrag(details, pageHeight),
      onVerticalDragEnd: (details) => route.endDrag(details, pageHeight),
      onVerticalDragCancel: route.cancelDrag,
      child: child,
    );
  }
}
