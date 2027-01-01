import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:spotiflac/screens/now_playing_screen.dart';
import 'package:spotiflac/theme/app_motion.dart';
import 'package:spotiflac/theme/spotiflac_theme.dart';

/// Inherited controller enabling [MiniPlayer] to expand interactively with the
/// finger into [NowPlayingScreen] and remain interruptible mid-flight.
class PlayerExpandScope extends InheritedNotifier<PlayerExpandController> {
  const PlayerExpandScope({
    super.key,
    required PlayerExpandController super.notifier,
    required super.child,
  });

  static PlayerExpandController? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<PlayerExpandScope>()
      ?.notifier;
}

class PlayerExpandController extends ChangeNotifier {
  bool get isExpanding => _active;
  String? get expandingMediaId => _active ? _mediaItem?.id : null;

  bool _active = false;
  Rect? _surfaceRect;
  Rect? _artworkRect;
  Widget? _artworkChild;
  MediaItem? _mediaItem;
  Color _surfaceColor = Colors.black;
  double _cornerRadius = 28;
  VoidCallback? _onStartHostDrag;
  ValueChanged<double>? _onUpdateHostDrag;
  ValueChanged<double>? _onEndHostDrag;
  VoidCallback? _onCancelHostDrag;

  void _attachHost({
    required VoidCallback onStart,
    required ValueChanged<double> onUpdate,
    required ValueChanged<double> onEnd,
    required VoidCallback onCancel,
  }) {
    _onStartHostDrag = onStart;
    _onUpdateHostDrag = onUpdate;
    _onEndHostDrag = onEnd;
    _onCancelHostDrag = onCancel;
  }

  void _detachHost() {
    _onStartHostDrag = null;
    _onUpdateHostDrag = null;
    _onEndHostDrag = null;
    _onCancelHostDrag = null;
  }

  void startExpand({
    required Rect surfaceRect,
    required Rect artworkRect,
    required Widget artworkChild,
    required MediaItem mediaItem,
    required Color surfaceColor,
    required double cornerRadius,
    required VoidCallback onCommitOpen,
  }) {
    _surfaceRect = surfaceRect;
    _artworkRect = artworkRect;
    _artworkChild = artworkChild;
    _mediaItem = mediaItem;
    _surfaceColor = surfaceColor;
    _cornerRadius = cornerRadius;
    _commitCallback = onCommitOpen;
    _active = true;
    _onStartHostDrag?.call();
    notifyListeners();
  }

  VoidCallback? _commitCallback;

  void updateDrag(double primaryDelta) => _onUpdateHostDrag?.call(primaryDelta);

  void endDrag(double primaryVelocity) =>
      _onEndHostDrag?.call(primaryVelocity);

  void cancelDrag() => _onCancelHostDrag?.call();

  void _finish({required bool committed}) {
    final commit = _commitCallback;
    _active = false;
    _surfaceRect = null;
    _artworkRect = null;
    _artworkChild = null;
    _mediaItem = null;
    _commitCallback = null;
    notifyListeners();
    if (committed) {
      commit?.call();
    }
  }
}

/// Hosts the interactive finger-following Mini Player -> Now Playing sheet above
/// shell tabs so the pointer stays alive on [MiniPlayer] and springs remain
/// interruptible until settled at full screen.
class PlayerExpandHost extends StatefulWidget {
  const PlayerExpandHost({super.key, required this.child});

  final Widget child;

  @override
  State<PlayerExpandHost> createState() => _PlayerExpandHostState();
}

class _PlayerExpandHostState extends State<PlayerExpandHost>
    with SingleTickerProviderStateMixin {
  final _controller = PlayerExpandController();
  late final AnimationController _anim =
      AnimationController(vsync: this, lowerBound: 0.0, upperBound: 1.0)
        ..addListener(() => setState(() {}));

  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _controller._attachHost(
      onStart: _handleStart,
      onUpdate: _handleUpdate,
      onEnd: _handleEnd,
      onCancel: _handleCancel,
    );
  }

  @override
  void dispose() {
    _controller._detachHost();
    _controller.dispose();
    _anim.dispose();
    super.dispose();
  }

  void _handleStart() {
    _generation++;
    _anim.stop();
  }

  void _handleUpdate(double primaryDelta) {
    if (!mounted) return;
    final height = math.max(320.0, MediaQuery.sizeOf(context).height * 0.78);
    _anim.value = (_anim.value - primaryDelta / height).clamp(0.0, 1.0);
  }

  void _handleEnd(double primaryVelocity) {
    if (!mounted || !_controller.isExpanding) return;
    final height = math.max(320.0, MediaQuery.sizeOf(context).height * 0.78);
    final velocity = (-primaryVelocity / height).clamp(-8.0, 8.0);
    final open =
        velocity > AppMotion.playerExpandVelocityThreshold ||
        (velocity >= -0.25 &&
            _anim.value >= AppMotion.playerExpandProgressThreshold);
    _settleTo(target: open ? 1.0 : 0.0, velocity: velocity);
  }

  void _handleCancel() {
    if (!mounted || !_controller.isExpanding) return;
    final open = _anim.value >= AppMotion.playerExpandProgressThreshold;
    _settleTo(target: open ? 1.0 : 0.0, velocity: 0.0);
  }

  void _settleTo({required double target, required double velocity}) {
    final gen = ++_generation;
    if (MediaQuery.disableAnimationsOf(context)) {
      _anim.value = target;
      _controller._finish(committed: target >= 1.0);
      return;
    }
    if (target >= 1.0) {
      HapticFeedback.selectionClick();
    }
    final sim = SpringSimulation(
      AppMotion.playerZoomSpring,
      _anim.value,
      target,
      velocity,
      tolerance: const Tolerance(distance: 1e-5, velocity: 1e-4),
    );
    _anim
        .animateWith(sim)
        .whenComplete(() {
          if (mounted && gen == _generation && _controller.isExpanding) {
            _anim.value = target;
            _controller._finish(committed: target >= 1.0);
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    final expanding =
        _controller.isExpanding &&
        _controller._surfaceRect != null &&
        _controller._artworkRect != null;
    return PlayerExpandScope(
      notifier: _controller,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (expanding) _buildOverlay(context),
        ],
      ),
    );
  }

  Widget _buildOverlay(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final topPad = MediaQuery.paddingOf(context).top;
    final t = _anim.value.clamp(0.0, 1.0);
    final startSurface = _controller._surfaceRect!;
    final endSurface = Offset.zero & size;
    final currentSurface = Rect.lerp(startSurface, endSurface, t)!;

    final startArt = _controller._artworkRect!;
    final targetArtSize = math.min(360.0, math.max(160.0, size.width - 64.0));
    final targetArtRect = Rect.fromLTWH(
      (size.width - targetArtSize) / 2,
      topPad + math.max(72.0, (size.height - topPad - targetArtSize) * 0.16),
      targetArtSize,
      targetArtSize,
    );
    final currentArt = Rect.lerp(startArt, targetArtRect, t)!;
    final surfaceRadius = lerpDouble(_controller._cornerRadius, 0, t)!;
    final artRadius = lerpDouble(6, 14, t)!;
    final playerBg = Theme.of(context).colorScheme.surface;
    final contentOpacity = const Interval(0.28, 0.92).transform(t);
    final media = _controller._mediaItem;
    final spotiflac = context.isSpotiFLAC;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onVerticalDragStart: (_) => _handleStart(),
      onVerticalDragUpdate: (d) => _handleUpdate(d.primaryDelta ?? 0),
      onVerticalDragEnd: (d) => _handleEnd(d.primaryVelocity ?? 0),
      onVerticalDragCancel: _handleCancel,
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: ColoredBox(
              color: Colors.black.withValues(alpha: 0.32 * t),
              child: const SizedBox.expand(),
            ),
          ),
          Positioned.fromRect(
            rect: currentSurface,
            child: RepaintBoundary(
              child: ClipRSuperellipse(
                borderRadius: BorderRadius.circular(surfaceRadius),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color.lerp(_controller._surfaceColor, playerBg, t),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (contentOpacity > 0)
                        FadeTransition(
                          opacity: AlwaysStoppedAnimation(contentOpacity),
                          child: media == null
                              ? const SizedBox.shrink()
                              : _ExpandPreviewBody(
                                  mediaItem: media,
                                  artBottom: targetArtRect.bottom,
                                  spotiflac: spotiflac,
                                ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fromRect(
            rect: currentArt,
            child: IgnorePointer(
              child: ClipRSuperellipse(
                borderRadius: BorderRadius.circular(artRadius),
                child: _controller._artworkChild!,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpandPreviewBody extends StatelessWidget {
  const _ExpandPreviewBody({
    required this.mediaItem,
    required this.artBottom,
    required this.spotiflac,
  });

  final MediaItem mediaItem;
  final double artBottom;
  final bool spotiflac;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final titleColor = spotiflac && dark ? Colors.white : scheme.onSurface;
    final artistColor = spotiflac && dark
        ? Colors.white70
        : scheme.onSurfaceVariant;
    return Padding(
      padding: EdgeInsets.fromLTRB(28, artBottom + 28, 28, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: SizedBox(
              width: 36,
              height: 5,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: artistColor.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(2.5),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            mediaItem.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            mediaItem.artist ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: artistColor),
          ),
        ],
      ),
    );
  }
}
