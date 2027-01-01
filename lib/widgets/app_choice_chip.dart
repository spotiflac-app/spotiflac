import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:spotiflac/theme/app_motion.dart';
import 'package:spotiflac/theme/app_tokens.dart';
import 'package:spotiflac/theme/material_expressive.dart';
import 'package:spotiflac/theme/spotiflac_theme.dart';
import 'package:spotiflac/widgets/app_icon.dart';

/// A single tonal selection inside a sheet, without a second glass layer.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.visualDensity,
    this.singleChoice = false,
    this.icon,
    this.count,
  });

  final Widget label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final VisualDensity? visualDensity;
  final bool singleChoice;
  final Widget? icon;
  final int? count;

  @override
  Widget build(BuildContext context) {
    if (materialExpressiveEnabled(context) && label is Text) {
      final text = label as Text;
      return MaterialExpressiveScope(
        child: M3EChip(
          label: text.data ?? text.textSpan?.toPlainText() ?? '',
          leading: icon == null ? null : symbolIconWidget(icon!),
          trailing: count == null ? null : Text('$count'),
          type: M3EChipType.filter,
          selected: selected,
          onPressed: onSelected == null ? null : () => onSelected!(!selected),
        ),
      );
    }
    if (!context.isSpotiFLAC) {
      final icon = this.icon == null ? null : symbolIconWidget(this.icon!);
      final content = count == null
          ? label
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [label, const SizedBox(width: 6), Text('$count')],
            );
      if (singleChoice) {
        return ChoiceChip(
          label: content,
          avatar: icon,
          selected: selected,
          onSelected: onSelected,
          visualDensity: visualDensity,
        );
      }
      return FilterChip(
        label: content,
        avatar: icon,
        selected: selected,
        onSelected: onSelected,
        visualDensity: visualDensity,
      );
    }
    final apple = context.appleColors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final selectedFill = singleChoice
        ? apple.accentPrimary
        : (dark ? apple.label : apple.label);
    final selectedForeground = singleChoice
        ? Colors.white
        : apple.systemBackground;
    final foreground = onSelected == null
        ? apple.tertiaryLabel
        : selected
        ? selectedForeground
        : apple.label;
    final motion = AppMotion.appleSnappy(context);
    return Semantics(
      selected: selected,
      button: true,
      enabled: onSelected != null,
      child: AnimatedContainer(
        duration: motion.duration,
        curve: motion.curve,
        decoration: ShapeDecoration(
          color: onSelected == null
              ? apple.quaternarySystemFill
              : selected
              ? selectedFill
              : apple.tertiarySystemFill,
          shape: const StadiumBorder(),
        ),
        child: CupertinoButton(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          minimumSize: const Size(
            AppTokens.minTouchTargetApple,
            AppTokens.buttonHeightRegular,
          ),
          borderRadius: BorderRadius.circular(24),
          color: Colors.transparent,
          disabledColor: Colors.transparent,
          onPressed: onSelected == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onSelected!(!selected);
                },
          child: DefaultTextStyle(
            style: AppleMusicTypography.subhead(
              context,
              weight: selected ? FontWeight.w600 : FontWeight.w500,
              color: foreground,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[icon!, const SizedBox(width: 8)],
                if (selected) ...[
                  Icon(CupertinoIcons.check_mark, size: 16, color: foreground),
                  const SizedBox(width: 6),
                ],
                Flexible(child: label),
                if (count != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    '$count',
                    style: const TextStyle(
                      fontFeatures: AppleMusicTypography.tabularFigures,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
