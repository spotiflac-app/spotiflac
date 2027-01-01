import 'package:flutter/material.dart';
import 'package:spotiflac/l10n/l10n.dart';
import 'package:spotiflac/theme/app_tokens.dart';
import 'package:spotiflac/theme/spotiflac_theme.dart';
import 'package:spotiflac/widgets/app_content_card.dart';
import 'package:spotiflac/widgets/app_icon.dart';
import 'package:spotiflac/widgets/app_shape.dart';
import 'package:spotiflac/widgets/expressive_button.dart';

/// Error card shown by detail screens: a dedicated rate-limit presentation
/// when the message looks like an HTTP 429, otherwise a generic error row.
///
/// Pass [onRetry] so the card offers a way out; a message with no action leaves
/// the user stuck on a dead screen.
class ErrorCard extends StatelessWidget {
  const ErrorCard({
    super.key,
    required this.error,
    required this.colorScheme,
    this.onRetry,
  });

  final String error;
  final ColorScheme colorScheme;

  /// Re-runs whatever failed. Omit only when the failure is deterministic
  /// (e.g. an unrecognized URL), where retrying cannot help.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isSpotiFLAC = context.isSpotiFLAC;
    final apple = context.appleColors;
    final displayError = context.friendlyError(error);
    final isRateLimit =
        error.contains('429') ||
        error.toLowerCase().contains('rate limit') ||
        error.toLowerCase().contains('too many requests');

    final title = isRateLimit ? context.l10n.errorRateLimited : null;
    final message = isRateLimit
        ? context.l10n.errorRateLimitedMessage
        : displayError;
    final icon = isRateLimit ? Icons.timer_off : Icons.error_outline;
    // A solid container with its paired on-color keeps text contrast.
    final background = isSpotiFLAC
        ? apple.secondarySystemBackground
        : colorScheme.errorContainer;
    final foreground = isSpotiFLAC ? apple.label : colorScheme.onErrorContainer;
    final iconColor = isSpotiFLAC ? apple.destructive : foreground;

    return AppContentCard(
      elevation: 0,
      color: background,
      spotiflacSurface: false,
      shape: isSpotiFLAC
          ? tokens.superellipseCard
          : RoundedRectangleBorder(borderRadius: tokens.borderRadiusCard),
      child: Padding(
        padding: EdgeInsets.all(tokens.gapLg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppIcon.adaptive(icon, color: iconColor),
            SizedBox(width: tokens.gapMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (title != null) ...[
                    Text(
                      title,
                      style: isSpotiFLAC
                          ? AppleMusicTypography.title3(
                              context,
                            ).copyWith(color: apple.label)
                          : TextStyle(
                              color: foreground,
                              fontWeight: FontWeight.bold,
                            ),
                    ),
                    SizedBox(height: tokens.gapXs),
                  ],
                  Text(
                    message,
                    style: isSpotiFLAC
                        ? AppleMusicTypography.subhead(
                            context,
                          ).copyWith(color: apple.secondaryLabel)
                        : Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(color: foreground),
                  ),
                  if (onRetry != null) ...[
                    SizedBox(height: tokens.gapMd),
                    ExpressiveButton(
                      tonal: !isSpotiFLAC,
                      onPressed: onRetry,
                      icon: isSpotiFLAC
                          ? AppIcon.adaptive(Icons.refresh, size: 18)
                          : const Icon(Icons.refresh, size: 18),
                      child: Text(context.l10n.dialogRetry),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Empty-state block with an optional call to action.
/// [action] provides an optional recovery path.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSpotiFLAC = context.isSpotiFLAC;
    final apple = context.appleColors;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(tokens.gapXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSpotiFLAC)
              AppIcon.adaptive(icon, size: 48, color: apple.tertiaryLabel)
            else
              AppShapeBadge(
                kind: AppShapes.badge,
                size: 112,
                color: colorScheme.secondaryContainer,
                child: AppIcon(
                  icon,
                  size: 52,
                  color: colorScheme.onSecondaryContainer,
                ),
              ),
            SizedBox(height: tokens.gapLg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: isSpotiFLAC
                  ? AppleMusicTypography.title3(
                      context,
                    ).copyWith(color: apple.label)
                  : theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
            ),
            if (message != null) ...[
              SizedBox(height: tokens.gapSm),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: isSpotiFLAC
                    ? AppleMusicTypography.subhead(
                        context,
                      ).copyWith(color: apple.secondaryLabel)
                    : theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
              ),
            ],
            if (action != null) ...[SizedBox(height: tokens.gapXl), action!],
          ],
        ),
      ),
    );
  }
}
