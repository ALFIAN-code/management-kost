import 'package:flutter/material.dart';

@immutable
class KostPalette extends ThemeExtension<KostPalette> {
  const KostPalette({
    required this.canvas,
    required this.surface,
    required this.surfaceSubtle,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.navActiveBg,
    required this.navActiveFg,
    required this.iconWell,
    required this.amber,
    required this.amberLight,
    required this.amberDeep,
    required this.pillAmberBg,
    required this.pillAmberFg,
    required this.pillBlueBg,
    required this.pillBlueFg,
    required this.pillGreenBg,
    required this.pillGreenFg,
    required this.pillRoseBg,
    required this.pillRoseFg,
    required this.cardShadowColor,
    required this.cardShadowHoverColor,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceSubtle;
  final Color border;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color navActiveBg;
  final Color navActiveFg;
  final Color iconWell;
  final Color amber;
  final Color amberLight;
  final Color amberDeep;
  final Color pillAmberBg;
  final Color pillAmberFg;
  final Color pillBlueBg;
  final Color pillBlueFg;
  final Color pillGreenBg;
  final Color pillGreenFg;
  final Color pillRoseBg;
  final Color pillRoseFg;
  final Color cardShadowColor;
  final Color cardShadowHoverColor;

  static const KostPalette light = KostPalette(
    canvas: Color(0xFFF4F4F6),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFF8F8FA),
    border: Color(0xFFEAEAEF),
    borderStrong: Color(0xFFDCDCE4),
    textPrimary: Color(0xFF111113),
    textSecondary: Color(0xFF71717A),
    textMuted: Color(0xFF9CA3AF),
    navActiveBg: Color(0xFF111113),
    navActiveFg: Color(0xFFFFFFFF),
    iconWell: Color(0xFFF4F4F6),
    amber: Color(0xFFF5A623),
    amberLight: Color(0xFFF7A940),
    amberDeep: Color(0xFFEE9314),
    pillAmberBg: Color(0xFFFFF4E5),
    pillAmberFg: Color(0xFFD97706),
    pillBlueBg: Color(0xFFEBF5FF),
    pillBlueFg: Color(0xFF2563EB),
    pillGreenBg: Color(0xFFECFDF5),
    pillGreenFg: Color(0xFF16A34A),
    pillRoseBg: Color(0xFFFEF2F2),
    pillRoseFg: Color(0xFFDC2626),
    cardShadowColor: Color(0x08111113),
    cardShadowHoverColor: Color(0x14111113),
  );

  static const KostPalette dark = KostPalette(
    canvas: Color(0xFF0F0F12),
    surface: Color(0xFF18181B),
    surfaceSubtle: Color(0xFF212126),
    border: Color(0xFF27272A),
    borderStrong: Color(0xFF3F3F46),
    textPrimary: Color(0xFFF4F4F5),
    textSecondary: Color(0xFFA1A1AA),
    textMuted: Color(0xFF71717A),
    navActiveBg: Color(0xFFFFFFFF),
    navActiveFg: Color(0xFF111113),
    iconWell: Color(0xFF27272A),
    amber: Color(0xFFF5A623),
    amberLight: Color(0xFFF7A940),
    amberDeep: Color(0xFFEE9314),
    pillAmberBg: Color(0x29F5A623),
    pillAmberFg: Color(0xFFFBBF24),
    pillBlueBg: Color(0x293B82F6),
    pillBlueFg: Color(0xFF60A5FA),
    pillGreenBg: Color(0x2922C55E),
    pillGreenFg: Color(0xFF4ADE80),
    pillRoseBg: Color(0x29EF4444),
    pillRoseFg: Color(0xFFF87171),
    cardShadowColor: Color(0x59000000),
    cardShadowHoverColor: Color(0x8C000000),
  );

  @override
  KostPalette copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceSubtle,
    Color? border,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? navActiveBg,
    Color? navActiveFg,
    Color? iconWell,
    Color? amber,
    Color? amberLight,
    Color? amberDeep,
    Color? pillAmberBg,
    Color? pillAmberFg,
    Color? pillBlueBg,
    Color? pillBlueFg,
    Color? pillGreenBg,
    Color? pillGreenFg,
    Color? pillRoseBg,
    Color? pillRoseFg,
    Color? cardShadowColor,
    Color? cardShadowHoverColor,
  }) {
    return KostPalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      navActiveBg: navActiveBg ?? this.navActiveBg,
      navActiveFg: navActiveFg ?? this.navActiveFg,
      iconWell: iconWell ?? this.iconWell,
      amber: amber ?? this.amber,
      amberLight: amberLight ?? this.amberLight,
      amberDeep: amberDeep ?? this.amberDeep,
      pillAmberBg: pillAmberBg ?? this.pillAmberBg,
      pillAmberFg: pillAmberFg ?? this.pillAmberFg,
      pillBlueBg: pillBlueBg ?? this.pillBlueBg,
      pillBlueFg: pillBlueFg ?? this.pillBlueFg,
      pillGreenBg: pillGreenBg ?? this.pillGreenBg,
      pillGreenFg: pillGreenFg ?? this.pillGreenFg,
      pillRoseBg: pillRoseBg ?? this.pillRoseBg,
      pillRoseFg: pillRoseFg ?? this.pillRoseFg,
      cardShadowColor: cardShadowColor ?? this.cardShadowColor,
      cardShadowHoverColor: cardShadowHoverColor ?? this.cardShadowHoverColor,
    );
  }

  @override
  KostPalette lerp(ThemeExtension<KostPalette>? other, double t) {
    if (other is! KostPalette) return this;
    return KostPalette(
      canvas: Color.lerp(canvas, other.canvas, t) ?? canvas,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      surfaceSubtle:
          Color.lerp(surfaceSubtle, other.surfaceSubtle, t) ?? surfaceSubtle,
      border: Color.lerp(border, other.border, t) ?? border,
      borderStrong:
          Color.lerp(borderStrong, other.borderStrong, t) ?? borderStrong,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      navActiveBg: Color.lerp(navActiveBg, other.navActiveBg, t) ?? navActiveBg,
      navActiveFg: Color.lerp(navActiveFg, other.navActiveFg, t) ?? navActiveFg,
      iconWell: Color.lerp(iconWell, other.iconWell, t) ?? iconWell,
      amber: Color.lerp(amber, other.amber, t) ?? amber,
      amberLight: Color.lerp(amberLight, other.amberLight, t) ?? amberLight,
      amberDeep: Color.lerp(amberDeep, other.amberDeep, t) ?? amberDeep,
      pillAmberBg: Color.lerp(pillAmberBg, other.pillAmberBg, t) ?? pillAmberBg,
      pillAmberFg: Color.lerp(pillAmberFg, other.pillAmberFg, t) ?? pillAmberFg,
      pillBlueBg: Color.lerp(pillBlueBg, other.pillBlueBg, t) ?? pillBlueBg,
      pillBlueFg: Color.lerp(pillBlueFg, other.pillBlueFg, t) ?? pillBlueFg,
      pillGreenBg: Color.lerp(pillGreenBg, other.pillGreenBg, t) ?? pillGreenBg,
      pillGreenFg: Color.lerp(pillGreenFg, other.pillGreenFg, t) ?? pillGreenFg,
      pillRoseBg: Color.lerp(pillRoseBg, other.pillRoseBg, t) ?? pillRoseBg,
      pillRoseFg: Color.lerp(pillRoseFg, other.pillRoseFg, t) ?? pillRoseFg,
      cardShadowColor:
          Color.lerp(cardShadowColor, other.cardShadowColor, t) ??
          cardShadowColor,
      cardShadowHoverColor:
          Color.lerp(cardShadowHoverColor, other.cardShadowHoverColor, t) ??
          cardShadowHoverColor,
    );
  }
}

extension KostPaletteContext on BuildContext {
  KostPalette get kost =>
      Theme.of(this).extension<KostPalette>() ?? KostPalette.light;
}
