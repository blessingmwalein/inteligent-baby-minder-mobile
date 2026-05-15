import 'package:flutter/material.dart';
import 'colors.dart';

class AppColorSchemes {
  AppColorSchemes._();

  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: AppPalette.terracotta500,
    onPrimary: Colors.white,
    primaryContainer: AppPalette.terracotta100,
    onPrimaryContainer: AppPalette.terracotta900,

    secondary: AppPalette.teal500,
    onSecondary: Colors.white,
    secondaryContainer: AppPalette.teal100,
    onSecondaryContainer: AppPalette.teal900,

    tertiary: AppPalette.warning,
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFFFDEACC),
    onTertiaryContainer: Color(0xFF5A3D0F),

    error: AppPalette.danger,
    onError: Colors.white,
    errorContainer: Color(0xFFFCD9D9),
    onErrorContainer: Color(0xFF5A1818),

    surface: AppPalette.neutral0,
    onSurface: Color(0xFF1F1B17),
    surfaceContainerHighest: AppPalette.neutral200,
    onSurfaceVariant: AppPalette.neutral600,

    outline: AppPalette.neutral300,
    outlineVariant: AppPalette.neutral200,

    shadow: Color(0x33C35C2F),
    scrim: Color(0x66000000),

    inverseSurface: AppPalette.neutral800,
    onInverseSurface: AppPalette.neutral50,
    inversePrimary: AppPalette.terracotta300,
  );

  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: AppPalette.terracotta300,
    onPrimary: AppPalette.terracotta900,
    primaryContainer: AppPalette.terracotta800,
    onPrimaryContainer: AppPalette.terracotta100,

    secondary: AppPalette.teal300,
    onSecondary: AppPalette.teal900,
    secondaryContainer: AppPalette.teal700,
    onSecondaryContainer: AppPalette.teal100,

    tertiary: Color(0xFFEAB766),
    onTertiary: Color(0xFF3A2A0A),
    tertiaryContainer: Color(0xFF5A3D0F),
    onTertiaryContainer: Color(0xFFFDEACC),

    error: Color(0xFFE48585),
    onError: Color(0xFF3A0F0F),
    errorContainer: Color(0xFF5A1818),
    onErrorContainer: Color(0xFFFCD9D9),

    surface: AppPalette.neutral900,
    onSurface: AppPalette.neutral50,
    surfaceContainerHighest: AppPalette.neutral800,
    onSurfaceVariant: AppPalette.neutral200,

    outline: AppPalette.neutral600,
    outlineVariant: AppPalette.neutral700,

    shadow: Color(0xCC000000),
    scrim: Color(0xCC000000),

    inverseSurface: AppPalette.neutral50,
    onInverseSurface: AppPalette.neutral800,
    inversePrimary: AppPalette.terracotta500,
  );
}

@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.triageNormal,
    required this.triageConsult,
    required this.triageUrgent,
    required this.triageEmergency,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.surfaceMuted,
    required this.surfaceElevated,
    required this.bubbleUser,
    required this.bubbleAssistant,
    required this.onBubbleUser,
    required this.onBubbleAssistant,
  });

  final Color triageNormal;
  final Color triageConsult;
  final Color triageUrgent;
  final Color triageEmergency;

  final Color success;
  final Color warning;
  final Color danger;
  final Color info;

  final Color surfaceMuted;
  final Color surfaceElevated;
  final Color bubbleUser;
  final Color bubbleAssistant;
  final Color onBubbleUser;
  final Color onBubbleAssistant;

  static const AppSemanticColors light = AppSemanticColors(
    triageNormal: AppPalette.success,
    triageConsult: AppPalette.warning,
    triageUrgent: Color(0xFFB8421F),
    triageEmergency: AppPalette.danger,
    success: AppPalette.success,
    warning: AppPalette.warning,
    danger: AppPalette.danger,
    info: AppPalette.info,
    surfaceMuted: AppPalette.neutral100,
    surfaceElevated: Colors.white,
    bubbleUser: AppPalette.terracotta500,
    bubbleAssistant: Colors.white,
    onBubbleUser: Colors.white,
    onBubbleAssistant: Color(0xFF1F1B17),
  );

  static const AppSemanticColors dark = AppSemanticColors(
    triageNormal: Color(0xFF7DBE9D),
    triageConsult: Color(0xFFEAB766),
    triageUrgent: Color(0xFFE48560),
    triageEmergency: Color(0xFFE48585),
    success: Color(0xFF7DBE9D),
    warning: Color(0xFFEAB766),
    danger: Color(0xFFE48585),
    info: Color(0xFF8DB4D2),
    surfaceMuted: AppPalette.neutral800,
    surfaceElevated: Color(0xFF2A2723),
    bubbleUser: AppPalette.terracotta400,
    bubbleAssistant: Color(0xFF2A2723),
    onBubbleUser: Colors.white,
    onBubbleAssistant: AppPalette.neutral50,
  );

  @override
  AppSemanticColors copyWith({
    Color? triageNormal,
    Color? triageConsult,
    Color? triageUrgent,
    Color? triageEmergency,
    Color? success,
    Color? warning,
    Color? danger,
    Color? info,
    Color? surfaceMuted,
    Color? surfaceElevated,
    Color? bubbleUser,
    Color? bubbleAssistant,
    Color? onBubbleUser,
    Color? onBubbleAssistant,
  }) {
    return AppSemanticColors(
      triageNormal: triageNormal ?? this.triageNormal,
      triageConsult: triageConsult ?? this.triageConsult,
      triageUrgent: triageUrgent ?? this.triageUrgent,
      triageEmergency: triageEmergency ?? this.triageEmergency,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      info: info ?? this.info,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      bubbleUser: bubbleUser ?? this.bubbleUser,
      bubbleAssistant: bubbleAssistant ?? this.bubbleAssistant,
      onBubbleUser: onBubbleUser ?? this.onBubbleUser,
      onBubbleAssistant: onBubbleAssistant ?? this.onBubbleAssistant,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      triageNormal: Color.lerp(triageNormal, other.triageNormal, t)!,
      triageConsult: Color.lerp(triageConsult, other.triageConsult, t)!,
      triageUrgent: Color.lerp(triageUrgent, other.triageUrgent, t)!,
      triageEmergency: Color.lerp(triageEmergency, other.triageEmergency, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      info: Color.lerp(info, other.info, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      bubbleUser: Color.lerp(bubbleUser, other.bubbleUser, t)!,
      bubbleAssistant: Color.lerp(bubbleAssistant, other.bubbleAssistant, t)!,
      onBubbleUser: Color.lerp(onBubbleUser, other.onBubbleUser, t)!,
      onBubbleAssistant: Color.lerp(onBubbleAssistant, other.onBubbleAssistant, t)!,
    );
  }
}

extension AppSemanticColorsContext on BuildContext {
  AppSemanticColors get semantic =>
      Theme.of(this).extension<AppSemanticColors>() ?? AppSemanticColors.light;
}
