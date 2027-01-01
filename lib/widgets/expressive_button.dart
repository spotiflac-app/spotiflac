import 'package:flutter/material.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:spotiflac/theme/app_tokens.dart';
import 'package:spotiflac/theme/material_expressive.dart';
import 'package:spotiflac/theme/spotiflac_theme.dart';
import 'package:spotiflac/widgets/app_icon.dart';
import 'package:spotiflac/widgets/app_press_scale.dart';

/// Expressive actions retain caller colors, disabled states and flexible labels.
class ExpressiveButton extends StatelessWidget {
  const ExpressiveButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.style,
    this.outlined = false,
    this.tonal = false,
    this.text = false,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final Widget? icon;
  final ButtonStyle? style;
  final bool outlined;
  final bool tonal;

  /// Low-emphasis action without a container, like [TextButton].
  final bool text;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon == null ? null : symbolIconWidget(this.icon!);
    if (context.isSpotiFLAC && style == null) {
      final apple = context.appleColors;
      final effectiveStyle = text
          ? TextButton.styleFrom(
              foregroundColor: apple.accentPrimary,
              disabledForegroundColor: apple.tertiaryLabel,
              minimumSize: const Size(
                AppTokens.minTouchTargetApple,
                AppTokens.buttonHeightRegular,
              ),
              shape: const StadiumBorder(),
              splashFactory: NoSplash.splashFactory,
            )
          : tonal
          ? FilledButton.styleFrom(
              backgroundColor: apple.secondarySystemBackground,
              foregroundColor: apple.label,
              disabledBackgroundColor: apple.quaternarySystemFill,
              disabledForegroundColor: apple.tertiaryLabel,
              minimumSize: const Size(
                AppTokens.minTouchTargetApple,
                AppTokens.buttonHeightRegular,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              shape: const StadiumBorder(),
              splashFactory: NoSplash.splashFactory,
            )
          : outlined
          ? OutlinedButton.styleFrom(
              foregroundColor: apple.label,
              disabledForegroundColor: apple.tertiaryLabel,
              side: BorderSide(color: apple.separator),
              minimumSize: const Size(
                AppTokens.minTouchTargetApple,
                AppTokens.buttonHeightRegular,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              shape: const StadiumBorder(),
              splashFactory: NoSplash.splashFactory,
            )
          : FilledButton.styleFrom(
              backgroundColor: apple.accentPrimary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: apple.quaternarySystemFill,
              disabledForegroundColor: apple.tertiaryLabel,
              minimumSize: const Size(
                AppTokens.minTouchTargetApple,
                AppTokens.buttonHeightRegular,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 22),
              shape: const StadiumBorder(),
              splashFactory: NoSplash.splashFactory,
            );
      final button = icon != null
          ? (text
                ? TextButton.icon(
                    onPressed: onPressed,
                    style: effectiveStyle,
                    icon: icon,
                    label: child,
                  )
                : outlined
                ? OutlinedButton.icon(
                    onPressed: onPressed,
                    style: effectiveStyle,
                    icon: icon,
                    label: child,
                  )
                : FilledButton.icon(
                    onPressed: onPressed,
                    style: effectiveStyle,
                    icon: icon,
                    label: child,
                  ))
          : (text
                ? TextButton(
                    onPressed: onPressed,
                    style: effectiveStyle,
                    child: child,
                  )
                : outlined
                ? OutlinedButton(
                    onPressed: onPressed,
                    style: effectiveStyle,
                    child: child,
                  )
                : FilledButton(
                    onPressed: onPressed,
                    style: effectiveStyle,
                    child: child,
                  ));
      return AppPressScale(
        enabled: onPressed != null,
        haptic: true,
        child: button,
      );
    }
    if (!materialExpressiveEnabled(context)) {
      if (icon != null) {
        // Keep the standard icon spacing and asymmetric padding.
        if (text) {
          return TextButton.icon(
            onPressed: onPressed,
            style: style,
            icon: icon,
            label: child,
          );
        }
        if (outlined) {
          return OutlinedButton.icon(
            onPressed: onPressed,
            style: style,
            icon: icon,
            label: child,
          );
        }
        if (tonal) {
          return FilledButton.tonalIcon(
            onPressed: onPressed,
            style: style,
            icon: icon,
            label: child,
          );
        }
        return FilledButton.icon(
          onPressed: onPressed,
          style: style,
          icon: icon,
          label: child,
        );
      }
      if (text) {
        return TextButton(onPressed: onPressed, style: style, child: child);
      }
      if (outlined) {
        return OutlinedButton(onPressed: onPressed, style: style, child: child);
      }
      if (tonal) {
        return FilledButton.tonal(
          onPressed: onPressed,
          style: style,
          child: child,
        );
      }
      return FilledButton(onPressed: onPressed, style: style, child: child);
    }
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[icon, const SizedBox(width: 8)],
        Flexible(child: child),
      ],
    );
    final states = <WidgetState>{if (onPressed == null) WidgetState.disabled};
    return MaterialExpressiveScope(
      child: M3EButton(
        onPressed: onPressed,
        style: text
            ? M3EButtonStyle.text
            : outlined
            ? M3EButtonStyle.outlined
            : tonal
            ? M3EButtonStyle.tonal
            : M3EButtonStyle.filled,
        decoration: M3EButtonDecoration(
          backgroundColor: style?.backgroundColor,
          foregroundColor: style?.foregroundColor,
          overlayColor: style?.overlayColor,
          side: style?.side,
          minimumSize:
              style?.minimumSize?.resolve(states) ?? const Size(48, 48),
          maximumSize: style?.maximumSize?.resolve(states),
          fixedSize: style?.fixedSize?.resolve(states),
          padding: style?.padding?.resolve(states),
          textStyle: style?.textStyle?.resolve(states),
          iconSize: style?.iconSize?.resolve(states),
        ),
        child: content,
      ),
    );
  }
}
