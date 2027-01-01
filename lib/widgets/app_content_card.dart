import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:spotiflac/theme/app_motion.dart';
import 'package:spotiflac/theme/app_tokens.dart';
import 'package:spotiflac/theme/material_expressive.dart';
import 'package:spotiflac/theme/spotiflac_theme.dart';

/// One inline surface, matching the metadata groups and dialog controls.
class AppContentCard extends StatelessWidget {
  const AppContentCard({
    super.key,
    required this.child,
    this.color,
    this.shape,
    this.elevation,
    this.clipBehavior = Clip.none,
    this.preserveColor = false,
    this.margin,
    this.onTap,
    this.onLongPress,
    this.spotiflacSurface = true,
  });

  final Widget child;
  final Color? color;
  final ShapeBorder? shape;
  final double? elevation;
  final Clip clipBehavior;
  final bool preserveColor;

  /// Outer margin; Material defaults to its card theme, SpotiFLAC to zero.
  final EdgeInsetsGeometry? margin;

  /// Makes the whole card pressable, with the expressive press feedback.
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// False keeps a plain [Card] under SpotiFLAC for surfaces that carry their
  /// own tinted color (errors, notices) rather than the SpotiFLAC control fill.
  final bool spotiflacSurface;

  @override
  Widget build(BuildContext context) {
    if (!context.isSpotiFLAC || !spotiflacSurface) {
      if (!context.isSpotiFLAC &&
          materialExpressiveEnabled(context) &&
          (shape == null || shape is RoundedRectangleBorder)) {
        final radius = shape is RoundedRectangleBorder
            ? (shape as RoundedRectangleBorder).borderRadius.resolve(
                Directionality.of(context),
              )
            : BorderRadius.circular(20);
        return Padding(
          padding:
              margin ?? CardTheme.of(context).margin ?? const EdgeInsets.all(4),
          child: MaterialExpressiveScope(
            child: M3ECard(
              variant: M3ECardVariant.filled,
              padding: EdgeInsets.zero,
              color: color,
              elevation: elevation ?? 0,
              // BorderSide.none would still paint as a hairline.
              border:
                  shape is RoundedRectangleBorder &&
                      (shape as RoundedRectangleBorder).side.style !=
                          BorderStyle.none
                  ? (shape as RoundedRectangleBorder).side
                  : null,
              borderRadius: radius,
              clipBehavior: onTap == null && onLongPress == null
                  ? clipBehavior
                  : Clip.antiAlias,
              onPressed: onTap,
              onLongPress: onLongPress,
              child: Material(color: Colors.transparent, child: child),
            ),
          ),
        );
      }
      final interactive = onTap != null || onLongPress != null;
      return Card(
        color: color,
        shape: shape,
        elevation: elevation,
        margin: margin,
        clipBehavior: interactive ? Clip.antiAlias : clipBehavior,
        child: interactive
            ? InkWell(onTap: onTap, onLongPress: onLongPress, child: child)
            : child,
      );
    }
    final tokens = context.tokens;
    final apple = context.appleColors;
    final content = DividerTheme(
      data: DividerTheme.of(context).copyWith(color: apple.separator),
      child: child,
    );
    final effectiveShape = shape ?? tokens.superellipseCard;
    final fillColor = preserveColor ? color : apple.secondarySystemBackground;
    final interactive = onTap != null || onLongPress != null;
    final surface = Material(
      color: fillColor,
      shape: effectiveShape,
      clipBehavior: Clip.antiAlias,
      child: interactive
          ? InkWell(
              onTap: onTap,
              onLongPress: onLongPress,
              highlightColor: apple.tertiarySystemFill,
              splashFactory: NoSplash.splashFactory,
              child: content,
            )
          : content,
    );
    final result = interactive
        ? _ApplePressScale(onTap: onTap != null, child: surface)
        : surface;
    return margin == null ? result : Padding(padding: margin!, child: result);
  }
}

class _ApplePressScale extends StatefulWidget {
  const _ApplePressScale({required this.onTap, required this.child});

  final bool onTap;
  final Widget child;

  @override
  State<_ApplePressScale> createState() => _ApplePressScaleState();
}

class _ApplePressScaleState extends State<_ApplePressScale> {
  bool _pressed = false;

  void _setPressed(bool next) {
    if (_pressed == next) return;
    setState(() => _pressed = next);
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    final release = AppMotion.appleMicroTap(context);
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        if (widget.onTap) HapticFeedback.lightImpact();
        _setPressed(true);
      },
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: _pressed
            ? const Duration(milliseconds: 60)
            : release.duration,
        curve: _pressed ? Curves.easeOut : release.curve,
        child: widget.child,
      ),
    );
  }
}
