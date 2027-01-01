import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotiflac/providers/runtime_profile_provider.dart';
import 'package:spotiflac/theme/app_tokens.dart';
import 'package:spotiflac/theme/spotiflac_theme.dart';
import 'package:spotiflac/widgets/app_icon.dart';
import 'package:spotiflac/widgets/app_icon_button.dart';
import 'package:spotiflac/widgets/spotiflac_chrome.dart';

/// The standard search field used by top-level app surfaces.
///
/// Keeping the decoration here prevents Settings, Store, and future search
/// surfaces from drifting into slightly different shapes and colors.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.clearTooltip,
    this.onChanged,
    required this.onClear,
    this.onSubmitted,
    this.prefixIcon,
    this.suffixIcon,
    this.focusNode,
    this.autofocus = false,
    this.samplesBackdrop = true,
  });

  final TextEditingController controller;
  final String hintText;
  final String clearTooltip;
  final ValueChanged<String>? onChanged;
  final VoidCallback onClear;
  final ValueChanged<String>? onSubmitted;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final FocusNode? focusNode;
  final bool autofocus;

  /// See [SpotiFLACGlass.samplesBackdrop]: false where the field scrolls over
  /// the plain page background.
  final bool samplesBackdrop;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final apple = context.appleColors;
    final spotiflac = context.isSpotiFLAC;
    final radius = BorderRadius.circular(
      spotiflac ? 28 : context.tokens.radiusSheet,
    );

    final field = ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        textInputAction: TextInputAction.search,
        style: spotiflac ? AppleMusicTypography.body(context) : null,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: spotiflac
              ? AppleMusicTypography.body(context, color: apple.tertiaryLabel)
              : null,
          prefixIcon:
              prefixIcon ??
              AppIcon(
                spotiflac ? CupertinoIcons.search : Icons.search,
                color: spotiflac ? apple.secondaryLabel : null,
              ),
          suffixIcon:
              suffixIcon ??
              (value.text.isEmpty
                  ? null
                  : AppIconButton(
                      tooltip: clearTooltip,
                      constraints: const BoxConstraints(
                        minWidth: AppTokens.minTouchTargetApple,
                        minHeight: AppTokens.minTouchTargetApple,
                      ),
                      icon: AppIcon(
                        spotiflac
                            ? CupertinoIcons.clear_circled_solid
                            : Icons.clear,
                        color: spotiflac ? apple.secondaryLabel : null,
                      ),
                      onPressed: () {
                        controller.clear();
                        onClear();
                      },
                    )),
          // Expressive search bar: an outline-free tonal pill. Focus keeps a
          // visible 2dp ring.
          border: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: spotiflac
                ? BorderSide.none
                : BorderSide(color: colorScheme.primary, width: 2),
          ),
          filled: true,
          fillColor: spotiflac
              ? (samplesBackdrop
                    ? Colors.transparent
                    : apple.tertiarySystemFill)
              : colorScheme.surfaceContainerHigh,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 12,
          ),
        ),
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
      ),
    );
    if (!spotiflac) return field;
    if (!samplesBackdrop) {
      return ClipRSuperellipse(borderRadius: radius, child: field);
    }
    return Consumer(
      builder: (context, ref, child) => SpotiFLACGlass.navigation(
        radius: 28,
        blurEnabled: ref.watch(spotiflacBlurEnabledProvider),
        samplesBackdrop: samplesBackdrop,
        child: child!,
      ),
      child: field,
    );
  }
}
