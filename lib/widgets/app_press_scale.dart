import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:spotiflac/theme/app_motion.dart';

/// Applies a tactile spring press-shrink (`0.96 -> 1.0`) to interactive
/// buttons without intercepting tap or drag gestures, and skips scaling when
/// `MediaQuery.disableAnimationsOf(context)` is enabled.
class AppPressScale extends StatefulWidget {
  const AppPressScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.pressedScale = AppMotion.buttonPressScaleFactor,
    this.haptic = false,
  });

  final Widget child;
  final bool enabled;
  final double pressedScale;
  final bool haptic;

  @override
  State<AppPressScale> createState() => _AppPressScaleState();
}

class _AppPressScaleState extends State<AppPressScale> {
  bool _pressed = false;

  void _setPressed(bool next) {
    if (_pressed == next || !mounted) return;
    setState(() => _pressed = next);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }
    final release = AppMotion.appleMicroTap(context);
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        if (widget.haptic) HapticFeedback.lightImpact();
        _setPressed(true);
      },
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: _pressed
            ? AppMotion.buttonPressDownDuration
            : release.duration,
        curve: _pressed ? Curves.easeOut : release.curve,
        child: widget.child,
      ),
    );
  }
}
