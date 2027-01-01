import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Single source of truth for the app's visual scale.
///
/// Reusable radii, spacing, artwork metrics and motion durations belong here.
///
/// Read it through [AppTokensContext.tokens] rather than
/// `Theme.of(context).extension<AppTokens>()`, so a widget rendered outside a
/// themed subtree (tests, isolated previews) still gets [AppTokens.standard].
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.radiusBadge,
    required this.radiusThumb,
    required this.radiusCover,
    required this.radiusControl,
    required this.radiusCard,
    required this.radiusSheet,
    required this.gapXs,
    required this.gapSm,
    required this.gapMd,
    required this.gapLg,
    required this.gapXl,
    required this.coverMini,
    required this.coverCompact,
    required this.coverList,
    required this.badgeFontSize,
    required this.badgePadding,
    required this.minTouchTarget,
    required this.headerExpandedHeight,
    required this.headerCollapsedTitleSize,
    required this.headerExpandedTitleSize,
    required this.motionFast,
    required this.motionMedium,
    required this.motionSlow,
    this.rowPaddingH = 20,
    this.rowPaddingV = 16,
    this.rowPaddingVCompact = 12,
    this.rowIconGap = 16,
    this.rowIconDividerIndent = 56,
    this.rowChevronSize = 24,
    this.rowMinHeight = 0,
    this.trackRowPaddingV = 10,
    this.headerSubtitleSize = 16,
    this.lyricsLineHeight = 1.4,
    this.lyricsLinePaddingV = 10,
    this.playerControlGap = 20,
    this.dialogInsetH = 40,
    this.marginScreen = 16,
    this.gapSection = 28,
    this.hairlineWidth = 0.5,
    this.bottomChromeClearance = 112,
    this.radiusMenu = 18,
  });

  /// The values every theme in the app uses today. Kept as the single
  /// definition so a future "compact"/"expressive" theme only overrides the
  /// handful of tokens it actually changes.
  static const AppTokens standard = AppTokens(
    radiusBadge: 6,
    radiusThumb: 8,
    radiusCover: 12,
    radiusControl: 16,
    radiusCard: 20,
    radiusSheet: 28,
    gapXs: 4,
    gapSm: 8,
    gapMd: 12,
    gapLg: 16,
    gapXl: 24,
    coverMini: 44,
    coverCompact: 48,
    coverList: 56,
    badgeFontSize: 11,
    badgePadding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    minTouchTarget: 48,
    headerExpandedHeight: 120,
    headerCollapsedTitleSize: 20,
    headerExpandedTitleSize: 28,
    motionFast: Duration(milliseconds: 150),
    motionMedium: Duration(milliseconds: 250),
    motionSlow: Duration(milliseconds: 400),
  );

  /// Material on desktop. Pointer input needs less row height than touch, so
  /// rows, row artwork and the page header tighten (M3 density -2) while
  /// radii, motion and the 48dp control target stay the same. SpotiFLAC registers
  /// its own copy of the tokens and is unaffected.
  static final AppTokens desktop = standard.copyWith(
    coverCompact: 40,
    coverList: 44,
    headerExpandedHeight: 96,
    rowPaddingH: 16,
    rowPaddingV: 10,
    rowPaddingVCompact: 6,
    rowIconGap: 12,
    rowIconDividerIndent: 52,
    rowChevronSize: 20,
    trackRowPaddingV: 6,
  );

  /// Quality/source pills and other inline chips drawn inside dense rows.
  final double radiusBadge;

  /// Small square artwork in list rows and grid cells.
  final double radiusThumb;

  /// Large artwork: detail headers, now playing, grid covers.
  final double radiusCover;

  /// Buttons, text fields and other interactive controls. Matches the radius
  /// already baked into [ThemeData.filledButtonTheme] and friends.
  final double radiusControl;

  /// Grouped containers: settings groups, section cards, info cards.
  final double radiusCard;

  /// Modal bottom sheets and the search fields styled to match them.
  final double radiusSheet;

  final double gapXs;
  final double gapSm;
  final double gapMd;
  final double gapLg;
  final double gapXl;

  /// Mini player artwork.
  final double coverMini;

  /// Dense rows (album track lists, pickers).
  final double coverCompact;

  /// Standard list row artwork.
  final double coverList;

  /// Floor for badge text. Anything smaller stops being legible at the default
  /// system font scale.
  final double badgeFontSize;

  final EdgeInsets badgePadding;

  /// Material's minimum interactive size. Applied to icon buttons and pills
  /// that were previously shrunk to 28-32dp.
  final double minTouchTarget;

  /// Expanded height of the collapsing headers shared by the tab roots and the
  /// settings-style sub-pages.
  final double headerExpandedHeight;

  final double headerCollapsedTitleSize;

  /// Material 3 large top app bar headline size used by collapsing headers.
  final double headerExpandedTitleSize;

  final Duration motionFast;
  final Duration motionMedium;
  final Duration motionSlow;

  /// Horizontal inset of settings-style rows; also their divider end indent.
  final double rowPaddingH;

  /// Vertical inset of tappable settings rows.
  final double rowPaddingV;

  /// Vertical inset of rows that already carry a tall trailing control
  /// (switches).
  final double rowPaddingVCompact;

  /// Space between a row's leading icon and its text.
  final double rowIconGap;

  /// Divider start indent for rows with a leading icon, so the line starts
  /// under the text instead of under the icon.
  final double rowIconDividerIndent;

  /// Disclosure chevron shown on navigable rows.
  final double rowChevronSize;

  /// Minimum content height of a settings row.
  final double rowMinHeight;

  /// Vertical inset of track rows in feeds, search results and their
  /// loading skeletons.
  final double trackRowPaddingV;

  /// Artist line under the title in album/collection headers.
  final double headerSubtitleSize;

  /// Line height multiplier for synced lyrics.
  final double lyricsLineHeight;

  /// Vertical space around each synced lyric line.
  final double lyricsLinePaddingV;

  /// Gap between the previous / play / next transport controls.
  final double playerControlGap;

  /// Horizontal screen inset of app dialogs.
  final double dialogInsetH;

  /// Horizontal outer gutter for cards and grids (`16 dp` cards / `20 dp` editorial).
  final double marginScreen;

  /// Vertical gap between shelf sections (`28-32 dp` [ESTIMATE]).
  final double gapSection;

  /// Divider hairline stroke width (`0.5 dp`).
  final double hairlineWidth;

  /// Bottom scroll clearance for floating tab bar + mini player (`112 dp` + inset [ESTIMATE]).
  final double bottomChromeClearance;

  /// Context and overflow menu continuous corner radius (`16-20 dp` [ESTIMATE]).
  final double radiusMenu;

  static const double minTouchFloor = 28.0;
  static const double minTouchTargetApple = 44.0;
  static const double marginEditorial = 20.0;
  static const double gapGridTight = 12.0;
  static const double gapGridLoose = 16.0;
  static const double controlGapBezeled = 12.0;
  static const double controlGapBezelless = 24.0;
  static const double controlEdgePadding = 10.0;
  static const double buttonHeightMini = 28.0;
  static const double buttonHeightSmall = 32.0;
  static const double buttonHeightRegular = 44.0;
  static const double buttonHeightLarge = 52.0;
  static const double buttonHeightXl = 64.0;
  static const double radiusCapsule = 999.0;

  /// Concentric inner radius (`max(4.0, parentRadius - inset)` [ESTIMATE]).
  static double concentricRadius(double parentRadius, double inset) =>
      math.max(4.0, parentRadius - inset);

  /// Device hairline width (`1 / devicePixelRatio` [ESTIMATE] capped at 0.5 dp).
  double hairlineOf(BuildContext context) {
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context);
    if (dpr == null || dpr <= 0) return hairlineWidth;
    return math.min(hairlineWidth, 1.0 / dpr);
  }

  BorderRadius get borderRadiusBadge => BorderRadius.circular(radiusBadge);
  BorderRadius get borderRadiusThumb => BorderRadius.circular(radiusThumb);
  BorderRadius get borderRadiusCover => BorderRadius.circular(radiusCover);
  BorderRadius get borderRadiusCard => BorderRadius.circular(radiusCard);

  /// Continuous superellipse shape matching SwiftUI `.continuous` corners.
  RoundedSuperellipseBorder superellipseShape(
    double radius, {
    BorderSide side = BorderSide.none,
  }) => RoundedSuperellipseBorder(
    borderRadius: BorderRadius.circular(radius),
    side: side,
  );

  RoundedSuperellipseBorder get superellipseThumb =>
      superellipseShape(radiusThumb);
  RoundedSuperellipseBorder get superellipseCover =>
      superellipseShape(radiusCover);
  RoundedSuperellipseBorder get superellipseCard =>
      superellipseShape(radiusCard);
  RoundedSuperellipseBorder get superellipseMenu =>
      superellipseShape(radiusMenu);

  /// Top-rounded continuous superellipse shape for Apple Music sheets.
  RoundedSuperellipseBorder get superellipseSheet => RoundedSuperellipseBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(radiusSheet)),
  );

  /// Top-rounded shape for modal bottom sheets.
  RoundedRectangleBorder get sheetShape => RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(radiusSheet)),
  );

  @override
  AppTokens copyWith({
    double? radiusBadge,
    double? radiusThumb,
    double? radiusCover,
    double? radiusControl,
    double? radiusCard,
    double? radiusSheet,
    double? gapXs,
    double? gapSm,
    double? gapMd,
    double? gapLg,
    double? gapXl,
    double? coverMini,
    double? coverCompact,
    double? coverList,
    double? badgeFontSize,
    EdgeInsets? badgePadding,
    double? minTouchTarget,
    double? headerExpandedHeight,
    double? headerCollapsedTitleSize,
    double? headerExpandedTitleSize,
    Duration? motionFast,
    Duration? motionMedium,
    Duration? motionSlow,
    double? rowPaddingH,
    double? rowPaddingV,
    double? rowPaddingVCompact,
    double? rowIconGap,
    double? rowIconDividerIndent,
    double? rowChevronSize,
    double? rowMinHeight,
    double? trackRowPaddingV,
    double? headerSubtitleSize,
    double? lyricsLineHeight,
    double? lyricsLinePaddingV,
    double? playerControlGap,
    double? dialogInsetH,
    double? marginScreen,
    double? gapSection,
    double? hairlineWidth,
    double? bottomChromeClearance,
    double? radiusMenu,
  }) {
    return AppTokens(
      radiusBadge: radiusBadge ?? this.radiusBadge,
      radiusThumb: radiusThumb ?? this.radiusThumb,
      radiusCover: radiusCover ?? this.radiusCover,
      radiusControl: radiusControl ?? this.radiusControl,
      radiusCard: radiusCard ?? this.radiusCard,
      radiusSheet: radiusSheet ?? this.radiusSheet,
      gapXs: gapXs ?? this.gapXs,
      gapSm: gapSm ?? this.gapSm,
      gapMd: gapMd ?? this.gapMd,
      gapLg: gapLg ?? this.gapLg,
      gapXl: gapXl ?? this.gapXl,
      coverMini: coverMini ?? this.coverMini,
      coverCompact: coverCompact ?? this.coverCompact,
      coverList: coverList ?? this.coverList,
      badgeFontSize: badgeFontSize ?? this.badgeFontSize,
      badgePadding: badgePadding ?? this.badgePadding,
      minTouchTarget: minTouchTarget ?? this.minTouchTarget,
      headerExpandedHeight: headerExpandedHeight ?? this.headerExpandedHeight,
      headerCollapsedTitleSize:
          headerCollapsedTitleSize ?? this.headerCollapsedTitleSize,
      headerExpandedTitleSize:
          headerExpandedTitleSize ?? this.headerExpandedTitleSize,
      motionFast: motionFast ?? this.motionFast,
      motionMedium: motionMedium ?? this.motionMedium,
      motionSlow: motionSlow ?? this.motionSlow,
      rowPaddingH: rowPaddingH ?? this.rowPaddingH,
      rowPaddingV: rowPaddingV ?? this.rowPaddingV,
      rowPaddingVCompact: rowPaddingVCompact ?? this.rowPaddingVCompact,
      rowIconGap: rowIconGap ?? this.rowIconGap,
      rowIconDividerIndent: rowIconDividerIndent ?? this.rowIconDividerIndent,
      rowChevronSize: rowChevronSize ?? this.rowChevronSize,
      rowMinHeight: rowMinHeight ?? this.rowMinHeight,
      trackRowPaddingV: trackRowPaddingV ?? this.trackRowPaddingV,
      headerSubtitleSize: headerSubtitleSize ?? this.headerSubtitleSize,
      lyricsLineHeight: lyricsLineHeight ?? this.lyricsLineHeight,
      lyricsLinePaddingV: lyricsLinePaddingV ?? this.lyricsLinePaddingV,
      playerControlGap: playerControlGap ?? this.playerControlGap,
      dialogInsetH: dialogInsetH ?? this.dialogInsetH,
      marginScreen: marginScreen ?? this.marginScreen,
      gapSection: gapSection ?? this.gapSection,
      hairlineWidth: hairlineWidth ?? this.hairlineWidth,
      bottomChromeClearance:
          bottomChromeClearance ?? this.bottomChromeClearance,
      radiusMenu: radiusMenu ?? this.radiusMenu,
    );
  }

  @override
  AppTokens lerp(covariant AppTokens? other, double t) {
    if (other == null) return this;
    return AppTokens(
      radiusBadge: lerpDouble(radiusBadge, other.radiusBadge, t),
      radiusThumb: lerpDouble(radiusThumb, other.radiusThumb, t),
      radiusCover: lerpDouble(radiusCover, other.radiusCover, t),
      radiusControl: lerpDouble(radiusControl, other.radiusControl, t),
      radiusCard: lerpDouble(radiusCard, other.radiusCard, t),
      radiusSheet: lerpDouble(radiusSheet, other.radiusSheet, t),
      gapXs: lerpDouble(gapXs, other.gapXs, t),
      gapSm: lerpDouble(gapSm, other.gapSm, t),
      gapMd: lerpDouble(gapMd, other.gapMd, t),
      gapLg: lerpDouble(gapLg, other.gapLg, t),
      gapXl: lerpDouble(gapXl, other.gapXl, t),
      coverMini: lerpDouble(coverMini, other.coverMini, t),
      coverCompact: lerpDouble(coverCompact, other.coverCompact, t),
      coverList: lerpDouble(coverList, other.coverList, t),
      badgeFontSize: lerpDouble(badgeFontSize, other.badgeFontSize, t),
      badgePadding:
          EdgeInsets.lerp(badgePadding, other.badgePadding, t) ?? badgePadding,
      minTouchTarget: lerpDouble(minTouchTarget, other.minTouchTarget, t),
      headerExpandedHeight: lerpDouble(
        headerExpandedHeight,
        other.headerExpandedHeight,
        t,
      ),
      headerCollapsedTitleSize: lerpDouble(
        headerCollapsedTitleSize,
        other.headerCollapsedTitleSize,
        t,
      ),
      headerExpandedTitleSize: lerpDouble(
        headerExpandedTitleSize,
        other.headerExpandedTitleSize,
        t,
      ),
      motionFast: t < 0.5 ? motionFast : other.motionFast,
      motionMedium: t < 0.5 ? motionMedium : other.motionMedium,
      motionSlow: t < 0.5 ? motionSlow : other.motionSlow,
      rowPaddingH: lerpDouble(rowPaddingH, other.rowPaddingH, t),
      rowPaddingV: lerpDouble(rowPaddingV, other.rowPaddingV, t),
      rowPaddingVCompact: lerpDouble(
        rowPaddingVCompact,
        other.rowPaddingVCompact,
        t,
      ),
      rowIconGap: lerpDouble(rowIconGap, other.rowIconGap, t),
      rowIconDividerIndent: lerpDouble(
        rowIconDividerIndent,
        other.rowIconDividerIndent,
        t,
      ),
      rowChevronSize: lerpDouble(rowChevronSize, other.rowChevronSize, t),
      rowMinHeight: lerpDouble(rowMinHeight, other.rowMinHeight, t),
      trackRowPaddingV: lerpDouble(trackRowPaddingV, other.trackRowPaddingV, t),
      headerSubtitleSize: lerpDouble(
        headerSubtitleSize,
        other.headerSubtitleSize,
        t,
      ),
      lyricsLineHeight: lerpDouble(lyricsLineHeight, other.lyricsLineHeight, t),
      lyricsLinePaddingV: lerpDouble(
        lyricsLinePaddingV,
        other.lyricsLinePaddingV,
        t,
      ),
      playerControlGap: lerpDouble(playerControlGap, other.playerControlGap, t),
      dialogInsetH: lerpDouble(dialogInsetH, other.dialogInsetH, t),
      marginScreen: lerpDouble(marginScreen, other.marginScreen, t),
      gapSection: lerpDouble(gapSection, other.gapSection, t),
      hairlineWidth: lerpDouble(hairlineWidth, other.hairlineWidth, t),
      bottomChromeClearance: lerpDouble(
        bottomChromeClearance,
        other.bottomChromeClearance,
        t,
      ),
      radiusMenu: lerpDouble(radiusMenu, other.radiusMenu, t),
    );
  }

  static double lerpDouble(double a, double b, double t) => a + (b - a) * t;
}

/// Liquid Glass material constants (`[ESTIMATE]` values from APPLE_MUSIC_DNA.md).
abstract final class AppleGlassMetrics {
  static const double regularBlurSigma = 26.0;
  static const double clearBlurSigma = 14.0;
  static const double standardBlurSigma = 14.0;
  static const double menuBlurSigma = 16.0;
  static const double sheetBlurSigma = 16.0;
  static const double navigationBlurSigma = 16.0;
  static const double regularSaturation = 1.7;
  static const double scrollEdgeFrostHeight = 36.0;
  static const double brightCoverLuminanceThreshold = 0.68;
  static const double solidClarityFloor = 0.15;
  static const double rimStrokeWidth = 1.05;
  static const double rimSubtleStrokeWidth = 0.6;
  static const double hairlineStrokeWidth = 0.5;
  static const double floatingShadowBlur = 8.0;
  static const Offset floatingShadowOffset = Offset(0, 2);
  static const double shadowAlphaLight = 0.08;
  static const double shadowAlphaDark = 0.14;
  static const List<double> quantizedBlurSigmas = <double>[2.0, 3.0, 6.0, 16.0];
  static const List<Color> rimColorsLight = <Color>[
    Color(0x99FFFFFF),
    Color(0x26FFFFFF),
    Color(0x52FFFFFF),
  ];
  static const List<Color> rimColorsDark = <Color>[
    Color(0x47FFFFFF),
    Color(0x12FFFFFF),
    Color(0x29FFFFFF),
  ];
  static const Color brightCoverScrim = Color(0x59000000);
  static const Color lightRegularTint = Color(0xADFFFFFF);
  static const Color darkRegularTint = Color(0xA126262A);
  static const Color lightClearTint = Color(0x38FFFFFF);
  static const Color darkClearTint = Color(0x47141418);
  static const Color outerHairlineLight = Color(0x16000000);
  static const Color outerHairlineDark = Color(0x38000000);
}

/// iOS 26 / 27.2 ("Made by Sound") semantic color tokens for Apple Music styling.
@immutable
class AppleMusicColors extends ThemeExtension<AppleMusicColors> {
  const AppleMusicColors({
    required this.systemBackground,
    required this.secondarySystemBackground,
    required this.tertiarySystemBackground,
    required this.systemGroupedBackground,
    required this.secondarySystemGroupedBackground,
    required this.label,
    required this.secondaryLabel,
    required this.tertiaryLabel,
    required this.quaternaryLabel,
    required this.systemFill,
    required this.secondarySystemFill,
    required this.tertiarySystemFill,
    required this.quaternarySystemFill,
    required this.separator,
    required this.opaqueSeparator,
    required this.systemGray,
    required this.systemGray2,
    required this.systemGray3,
    required this.systemGray4,
    required this.systemGray5,
    required this.systemGray6,
    required this.accentPrimary,
    required this.favoriteStar,
    required this.destructive,
    required this.success,
    required this.legacyAccent,
  });

  final Color systemBackground;
  final Color secondarySystemBackground;
  final Color tertiarySystemBackground;
  final Color systemGroupedBackground;
  final Color secondarySystemGroupedBackground;
  final Color label;
  final Color secondaryLabel;
  final Color tertiaryLabel;
  final Color quaternaryLabel;
  final Color systemFill;
  final Color secondarySystemFill;
  final Color tertiarySystemFill;
  final Color quaternarySystemFill;
  final Color separator;
  final Color opaqueSeparator;
  final Color systemGray;
  final Color systemGray2;
  final Color systemGray3;
  final Color systemGray4;
  final Color systemGray5;
  final Color systemGray6;
  final Color accentPrimary;
  final Color favoriteStar;
  final Color destructive;
  final Color success;
  final Color legacyAccent;

  static const AppleMusicColors light = AppleMusicColors(
    systemBackground: Color(0xFFFFFFFF),
    secondarySystemBackground: Color(0xFFF2F2F7),
    tertiarySystemBackground: Color(0xFFFFFFFF),
    systemGroupedBackground: Color(0xFFF2F2F7),
    secondarySystemGroupedBackground: Color(0xFFFFFFFF),
    label: Color(0xFF000000),
    secondaryLabel: Color(0xC43C3C43),
    tertiaryLabel: Color(0x4D3C3C43),
    quaternaryLabel: Color(0x2E3C3C43),
    systemFill: Color(0x33787880),
    secondarySystemFill: Color(0x29787880),
    tertiarySystemFill: Color(0x1F767680),
    quaternarySystemFill: Color(0x14747480),
    separator: Color(0x4A3C3C43),
    opaqueSeparator: Color(0xFFC6C6C8),
    systemGray: Color(0xFF8E8E93),
    systemGray2: Color(0xFFAEAEB2),
    systemGray3: Color(0xFFC7C7CC),
    systemGray4: Color(0xFFD1D1D6),
    systemGray5: Color(0xFFE5E5EA),
    systemGray6: Color(0xFFF2F2F7),
    accentPrimary: Color(0xFF0088FF),
    favoriteStar: Color(0xFFFFCC00),
    destructive: Color(0xFFFF383C),
    success: Color(0xFF34C759),
    legacyAccent: Color(0xFFFA243C),
  );

  static const AppleMusicColors lightHighContrast = AppleMusicColors(
    systemBackground: Color(0xFFFFFFFF),
    secondarySystemBackground: Color(0xFFEBEBF0),
    tertiarySystemBackground: Color(0xFFFFFFFF),
    systemGroupedBackground: Color(0xFFEBEBF0),
    secondarySystemGroupedBackground: Color(0xFFFFFFFF),
    label: Color(0xFF000000),
    secondaryLabel: Color(0xB83C3C43),
    tertiaryLabel: Color(0x613C3C43),
    quaternaryLabel: Color(0x423C3C43),
    systemFill: Color(0x47787880),
    secondarySystemFill: Color(0x3D787880),
    tertiarySystemFill: Color(0x33767680),
    quaternarySystemFill: Color(0x24747480),
    separator: Color(0x5E3C3C43),
    opaqueSeparator: Color(0xFFC6C6C8),
    systemGray: Color(0xFF6C6C70),
    systemGray2: Color(0xFFAEAEB2),
    systemGray3: Color(0xFFC7C7CC),
    systemGray4: Color(0xFFD1D1D6),
    systemGray5: Color(0xFFE5E5EA),
    systemGray6: Color(0xFFF2F2F7),
    accentPrimary: Color(0xFF1E6EF4),
    favoriteStar: Color(0xFFB26A00),
    destructive: Color(0xFFD70015),
    success: Color(0xFF248A3D),
    legacyAccent: Color(0xFFD30F45),
  );

  static const AppleMusicColors dark = AppleMusicColors(
    systemBackground: Color(0xFF000000),
    secondarySystemBackground: Color(0xFF1C1C1E),
    tertiarySystemBackground: Color(0xFF2C2C2E),
    systemGroupedBackground: Color(0xFF000000),
    secondarySystemGroupedBackground: Color(0xFF1C1C1E),
    label: Color(0xFFFFFFFF),
    secondaryLabel: Color(0x99EBEBF5),
    tertiaryLabel: Color(0x4DEBEBF5),
    quaternaryLabel: Color(0x29EBEBF5),
    systemFill: Color(0x5C787880),
    secondarySystemFill: Color(0x52787880),
    tertiarySystemFill: Color(0x3D767680),
    quaternarySystemFill: Color(0x2E767680),
    separator: Color(0x99545458),
    opaqueSeparator: Color(0xFF38383A),
    systemGray: Color(0xFF8E8E93),
    systemGray2: Color(0xFF636366),
    systemGray3: Color(0xFF48484A),
    systemGray4: Color(0xFF3A3A3C),
    systemGray5: Color(0xFF2C2C2E),
    systemGray6: Color(0xFF1C1C1E),
    accentPrimary: Color(0xFF0091FF),
    favoriteStar: Color(0xFFFFD600),
    destructive: Color(0xFFFF4245),
    success: Color(0xFF30D158),
    legacyAccent: Color(0xFFFA243C),
  );

  static const AppleMusicColors darkElevated = AppleMusicColors(
    systemBackground: Color(0xFF1C1C1E),
    secondarySystemBackground: Color(0xFF2C2C2E),
    tertiarySystemBackground: Color(0xFF3A3A3C),
    systemGroupedBackground: Color(0xFF1C1C1E),
    secondarySystemGroupedBackground: Color(0xFF2C2C2E),
    label: Color(0xFFFFFFFF),
    secondaryLabel: Color(0x99EBEBF5),
    tertiaryLabel: Color(0x4DEBEBF5),
    quaternaryLabel: Color(0x29EBEBF5),
    systemFill: Color(0x5C787880),
    secondarySystemFill: Color(0x52787880),
    tertiarySystemFill: Color(0x3D767680),
    quaternarySystemFill: Color(0x2E767680),
    separator: Color(0x99D2D2D2),
    opaqueSeparator: Color(0xFF38383A),
    systemGray: Color(0xFF8E8E93),
    systemGray2: Color(0xFF636366),
    systemGray3: Color(0xFF48484A),
    systemGray4: Color(0xFF3A3A3C),
    systemGray5: Color(0xFF2C2C2E),
    systemGray6: Color(0xFF1C1C1E),
    accentPrimary: Color(0xFF0091FF),
    favoriteStar: Color(0xFFFFD600),
    destructive: Color(0xFFFF4245),
    success: Color(0xFF30D158),
    legacyAccent: Color(0xFFFF375F),
  );

  static const double favoriteStarLightStrokeWidth = 0.75;
  static const Color favoriteStarInk = Color(0xFFB26A00);
  static const Color favoriteStarInkHighContrast = Color(0xFFB25000);

  /// Accessible foreground yellow/amber for star icons or labels on light
  /// surfaces (`#FFCC00` stays for dark-backed badges; `#B26A00`/`#B25000`
  /// [ESTIMATE] gives readable ink on white).
  Color favoriteStarForeground(
    Brightness brightness, {
    bool highContrast = false,
  }) {
    if (brightness == Brightness.dark) return favoriteStar;
    return highContrast ? favoriteStarInkHighContrast : favoriteStarInk;
  }

  static const AppleMusicColors darkHighContrast = AppleMusicColors(
    systemBackground: Color(0xFF000000),
    secondarySystemBackground: Color(0xFF242426),
    tertiarySystemBackground: Color(0xFF363638),
    systemGroupedBackground: Color(0xFF000000),
    secondarySystemGroupedBackground: Color(0xFF242426),
    label: Color(0xFFFFFFFF),
    secondaryLabel: Color(0xB8EBEBF5),
    tertiaryLabel: Color(0x61EBEBF5),
    quaternaryLabel: Color(0x3DEBEBF5),
    systemFill: Color(0x70787880),
    secondarySystemFill: Color(0x66787880),
    tertiarySystemFill: Color(0x52767680),
    quaternarySystemFill: Color(0x3D767680),
    separator: Color(0xAD545458),
    opaqueSeparator: Color(0xFF38383A),
    systemGray: Color(0xFFAEAEB2),
    systemGray2: Color(0xFF636366),
    systemGray3: Color(0xFF48484A),
    systemGray4: Color(0xFF3A3A3C),
    systemGray5: Color(0xFF2C2C2E),
    systemGray6: Color(0xFF1C1C1E),
    accentPrimary: Color(0xFF5CB8FF),
    favoriteStar: Color(0xFFFFD600),
    destructive: Color(0xFFFF6961),
    success: Color(0xFF30DB5B),
    legacyAccent: Color(0xFFFF6482),
  );

  static const AppleMusicColors darkElevatedHighContrast = AppleMusicColors(
    systemBackground: Color(0xFF242426),
    secondarySystemBackground: Color(0xFF363638),
    tertiarySystemBackground: Color(0xFF444446),
    systemGroupedBackground: Color(0xFF1C1C1E),
    secondarySystemGroupedBackground: Color(0xFF363638),
    label: Color(0xFFFFFFFF),
    secondaryLabel: Color(0xB8EBEBF5),
    tertiaryLabel: Color(0x61EBEBF5),
    quaternaryLabel: Color(0x3DEBEBF5),
    systemFill: Color(0x70787880),
    secondarySystemFill: Color(0x66787880),
    tertiarySystemFill: Color(0x52767680),
    quaternarySystemFill: Color(0x3D767680),
    separator: Color(0xB8D2D2D2),
    opaqueSeparator: Color(0xFF38383A),
    systemGray: Color(0xFFAEAEB2),
    systemGray2: Color(0xFF636366),
    systemGray3: Color(0xFF48484A),
    systemGray4: Color(0xFF3A3A3C),
    systemGray5: Color(0xFF2C2C2E),
    systemGray6: Color(0xFF1C1C1E),
    accentPrimary: Color(0xFF5CB8FF),
    favoriteStar: Color(0xFFFFD600),
    destructive: Color(0xFFFF6961),
    success: Color(0xFF30DB5B),
    legacyAccent: Color(0xFFFF6482),
  );

  static AppleMusicColors resolve({
    required Brightness brightness,
    bool highContrast = false,
    bool elevated = false,
  }) {
    if (brightness == Brightness.dark) {
      if (highContrast) {
        return elevated ? darkElevatedHighContrast : darkHighContrast;
      }
      return elevated ? darkElevated : dark;
    }
    return highContrast ? lightHighContrast : light;
  }

  @override
  AppleMusicColors copyWith({
    Color? systemBackground,
    Color? secondarySystemBackground,
    Color? tertiarySystemBackground,
    Color? systemGroupedBackground,
    Color? secondarySystemGroupedBackground,
    Color? label,
    Color? secondaryLabel,
    Color? tertiaryLabel,
    Color? quaternaryLabel,
    Color? systemFill,
    Color? secondarySystemFill,
    Color? tertiarySystemFill,
    Color? quaternarySystemFill,
    Color? separator,
    Color? opaqueSeparator,
    Color? systemGray,
    Color? systemGray2,
    Color? systemGray3,
    Color? systemGray4,
    Color? systemGray5,
    Color? systemGray6,
    Color? accentPrimary,
    Color? favoriteStar,
    Color? destructive,
    Color? success,
    Color? legacyAccent,
  }) {
    return AppleMusicColors(
      systemBackground: systemBackground ?? this.systemBackground,
      secondarySystemBackground:
          secondarySystemBackground ?? this.secondarySystemBackground,
      tertiarySystemBackground:
          tertiarySystemBackground ?? this.tertiarySystemBackground,
      systemGroupedBackground:
          systemGroupedBackground ?? this.systemGroupedBackground,
      secondarySystemGroupedBackground:
          secondarySystemGroupedBackground ??
          this.secondarySystemGroupedBackground,
      label: label ?? this.label,
      secondaryLabel: secondaryLabel ?? this.secondaryLabel,
      tertiaryLabel: tertiaryLabel ?? this.tertiaryLabel,
      quaternaryLabel: quaternaryLabel ?? this.quaternaryLabel,
      systemFill: systemFill ?? this.systemFill,
      secondarySystemFill: secondarySystemFill ?? this.secondarySystemFill,
      tertiarySystemFill: tertiarySystemFill ?? this.tertiarySystemFill,
      quaternarySystemFill: quaternarySystemFill ?? this.quaternarySystemFill,
      separator: separator ?? this.separator,
      opaqueSeparator: opaqueSeparator ?? this.opaqueSeparator,
      systemGray: systemGray ?? this.systemGray,
      systemGray2: systemGray2 ?? this.systemGray2,
      systemGray3: systemGray3 ?? this.systemGray3,
      systemGray4: systemGray4 ?? this.systemGray4,
      systemGray5: systemGray5 ?? this.systemGray5,
      systemGray6: systemGray6 ?? this.systemGray6,
      accentPrimary: accentPrimary ?? this.accentPrimary,
      favoriteStar: favoriteStar ?? this.favoriteStar,
      destructive: destructive ?? this.destructive,
      success: success ?? this.success,
      legacyAccent: legacyAccent ?? this.legacyAccent,
    );
  }

  @override
  AppleMusicColors lerp(covariant AppleMusicColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return AppleMusicColors(
      systemBackground: l(systemBackground, other.systemBackground),
      secondarySystemBackground: l(
        secondarySystemBackground,
        other.secondarySystemBackground,
      ),
      tertiarySystemBackground: l(
        tertiarySystemBackground,
        other.tertiarySystemBackground,
      ),
      systemGroupedBackground: l(
        systemGroupedBackground,
        other.systemGroupedBackground,
      ),
      secondarySystemGroupedBackground: l(
        secondarySystemGroupedBackground,
        other.secondarySystemGroupedBackground,
      ),
      label: l(label, other.label),
      secondaryLabel: l(secondaryLabel, other.secondaryLabel),
      tertiaryLabel: l(tertiaryLabel, other.tertiaryLabel),
      quaternaryLabel: l(quaternaryLabel, other.quaternaryLabel),
      systemFill: l(systemFill, other.systemFill),
      secondarySystemFill: l(secondarySystemFill, other.secondarySystemFill),
      tertiarySystemFill: l(tertiarySystemFill, other.tertiarySystemFill),
      quaternarySystemFill: l(quaternarySystemFill, other.quaternarySystemFill),
      separator: l(separator, other.separator),
      opaqueSeparator: l(opaqueSeparator, other.opaqueSeparator),
      systemGray: l(systemGray, other.systemGray),
      systemGray2: l(systemGray2, other.systemGray2),
      systemGray3: l(systemGray3, other.systemGray3),
      systemGray4: l(systemGray4, other.systemGray4),
      systemGray5: l(systemGray5, other.systemGray5),
      systemGray6: l(systemGray6, other.systemGray6),
      accentPrimary: l(accentPrimary, other.accentPrimary),
      favoriteStar: l(favoriteStar, other.favoriteStar),
      destructive: l(destructive, other.destructive),
      success: l(success, other.success),
      legacyAccent: l(legacyAccent, other.legacyAccent),
    );
  }
}

extension AppTokensContext on BuildContext {
  /// The active [AppTokens]. Falls back to [AppTokens.standard] when the widget
  /// is built outside a theme that registered the extension.
  AppTokens get tokens =>
      Theme.of(this).extension<AppTokens>() ?? AppTokens.standard;

  /// Apple Music iOS 26 / 27.2 semantic color tokens.
  AppleMusicColors get appleColors {
    final theme = Theme.of(this);
    return theme.extension<AppleMusicColors>() ??
        AppleMusicColors.resolve(
          brightness: theme.brightness,
          highContrast: MediaQuery.maybeHighContrastOf(this) ?? false,
        );
  }
}
