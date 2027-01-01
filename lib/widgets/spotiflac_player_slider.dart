import 'package:flutter/material.dart';
import 'package:spotiflac/theme/app_motion.dart';

/// A continuous player track with no thumb that expands interactively on drag.
class SpotiFLACPlayerSlider extends StatefulWidget {
  static const horizontalInset = 8.0;

  const SpotiFLACPlayerSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.max = 1,
    this.activeColor = Colors.white,
    this.inactiveColor = const Color(0x2EFFFFFF),
    this.onChangeStart,
    this.onChangeEnd,
    this.trackHeight = 6,
    this.height = 44,
    this.inset = horizontalInset,
  });

  /// The track thickness; the desktop capsule uses a hairline, as Music.
  final double trackHeight;

  /// The touch band around the track.
  final double height;

  /// Horizontal padding before and after the track.
  final double inset;

  final double value;
  final double max;
  final Color activeColor;
  final Color inactiveColor;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeStart;
  final ValueChanged<double>? onChangeEnd;

  @override
  State<SpotiFLACPlayerSlider> createState() => _SpotiFLACPlayerSliderState();
}

class _SpotiFLACPlayerSliderState extends State<SpotiFLACPlayerSlider> {
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    final expandedHeight = widget.trackHeight <= 3
        ? widget.trackHeight + 2
        : (widget.trackHeight + 4).clamp(widget.trackHeight, 10.0);
    final targetTrackHeight = _dragging ? expandedHeight : widget.trackHeight;
    final motion = AppMotion.appleMicroTap(context);
    return SizedBox(
      height: widget.height,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: targetTrackHeight),
        duration: motion.duration,
        curve: motion.curve,
        builder: (context, trackHeight, _) => SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: trackHeight,
            trackGap: 0,
            trackShape: const RoundedRectSliderTrackShape(),
            thumbShape: SliderComponentShape.noThumb,
            overlayShape: SliderComponentShape.noOverlay,
            showValueIndicator: ShowValueIndicator.never,
          ),
          child: Slider(
            padding: EdgeInsets.symmetric(horizontal: widget.inset),
            value: widget.value,
            max: widget.max,
            activeColor: widget.activeColor,
            inactiveColor: widget.inactiveColor,
            onChanged: widget.onChanged,
            onChangeStart: (v) {
              if (!_dragging) setState(() => _dragging = true);
              widget.onChangeStart?.call(v);
            },
            onChangeEnd: (v) {
              if (_dragging) setState(() => _dragging = false);
              widget.onChangeEnd?.call(v);
            },
          ),
        ),
      ),
    );
  }
}
