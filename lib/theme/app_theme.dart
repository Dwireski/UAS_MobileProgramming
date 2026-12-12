import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palet dan tipografi sistem desain "Warm Culinary Editorial".
///
/// Mengikuti disiplin dua warna kromatik utama: Terracotta (aksen utama aksi)
/// dan Olive (status selesai/kemajuan dapur), di atas permukaan kertas hangat.
@immutable
class CulinaryColors extends ThemeExtension<CulinaryColors> {
  const CulinaryColors({
    required this.canvas,
    required this.card,
    required this.surfaceLow,
    required this.surfaceContainer,
    required this.surfaceHigh,
    required this.blushTint,
    required this.onBlushTint,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.terracotta,
    required this.onTerracotta,
    required this.terracottaDeep,
    required this.olive,
    required this.onOlive,
    required this.oliveTint,
    required this.onOliveTint,
    required this.toastBg,
    required this.toastAction,
    required this.shadowColor,
  });

  final Color canvas;
  final Color card;
  final Color surfaceLow;
  final Color surfaceContainer;
  final Color surfaceHigh;
  final Color blushTint;
  final Color onBlushTint;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color terracotta;
  final Color onTerracotta;
  final Color terracottaDeep;
  final Color olive;
  final Color onOlive;
  final Color oliveTint;
  final Color onOliveTint;
  final Color toastBg;
  final Color toastAction;
  final Color shadowColor;

  static const CulinaryColors light = CulinaryColors(
    canvas: Color(0xFFFFF8F6),
    card: Color(0xFFFFFFFF),
    surfaceLow: Color(0xFFFBF2EF),
    surfaceContainer: Color(0xFFF5ECEA),
    surfaceHigh: Color(0xFFEFE6E4),
    blushTint: Color(0xFFFDEEE9),
    onBlushTint: Color(0xFF7C2D17),
    border: Color(0xFFE6DDD3),
    textPrimary: Color(0xFF1F1B1A),
    textSecondary: Color(0xFF55423D),
    // Diverifikasi >= 5.3:1 di seluruh surface mode terang (termasuk surfaceHigh).
    textMuted: Color(0xFF6E5953),
    terracotta: Color(0xFF984229),
    onTerracotta: Color(0xFFFFFFFF),
    terracottaDeep: Color(0xFFB7593F),
    olive: Color(0xFF2C402E),
    onOlive: Color(0xFFFFFFFF),
    oliveTint: Color(0xFFD1E9CF),
    onOliveTint: Color(0xFF243826),
    toastBg: Color(0xFF322B29),
    toastAction: Color(0xFFE8BE78),
    shadowColor: Color(0x142C2019),
  );

  static const CulinaryColors dark = CulinaryColors(
    canvas: Color(0xFF181413),
    card: Color(0xFF241E1C),
    surfaceLow: Color(0xFF201A19),
    surfaceContainer: Color(0xFF2A2321),
    surfaceHigh: Color(0xFF352D2A),
    blushTint: Color(0xFF3D2118),
    onBlushTint: Color(0xFFFFDBD1),
    border: Color(0xFF3F3431),
    textPrimary: Color(0xFFF8EFED),
    textSecondary: Color(0xFFD5C3BD),
    // Diverifikasi >= 6.1:1 di seluruh surface mode gelap.
    textMuted: Color(0xFFAEA09B),
    terracotta: Color(0xFFE58A6E),
    onTerracotta: Color(0xFF2B0700),
    terracottaDeep: Color(0xFFC26247),
    olive: Color(0xFF8EB892),
    onOlive: Color(0xFF0C2010),
    oliveTint: Color(0xFF233625),
    onOliveTint: Color(0xFFD1E9CF),
    toastBg: Color(0xFF3B322F),
    toastAction: Color(0xFFE8BE78),
    shadowColor: Color(0x40000000),
  );

  @override
  CulinaryColors copyWith({
    Color? canvas,
    Color? card,
    Color? surfaceLow,
    Color? surfaceContainer,
    Color? surfaceHigh,
    Color? blushTint,
    Color? onBlushTint,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? terracotta,
    Color? onTerracotta,
    Color? terracottaDeep,
    Color? olive,
    Color? onOlive,
    Color? oliveTint,
    Color? onOliveTint,
    Color? toastBg,
    Color? toastAction,
    Color? shadowColor,
  }) {
    return CulinaryColors(
      canvas: canvas ?? this.canvas,
      card: card ?? this.card,
      surfaceLow: surfaceLow ?? this.surfaceLow,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      surfaceHigh: surfaceHigh ?? this.surfaceHigh,
      blushTint: blushTint ?? this.blushTint,
      onBlushTint: onBlushTint ?? this.onBlushTint,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      terracotta: terracotta ?? this.terracotta,
      onTerracotta: onTerracotta ?? this.onTerracotta,
      terracottaDeep: terracottaDeep ?? this.terracottaDeep,
      olive: olive ?? this.olive,
      onOlive: onOlive ?? this.onOlive,
      oliveTint: oliveTint ?? this.oliveTint,
      onOliveTint: onOliveTint ?? this.onOliveTint,
      toastBg: toastBg ?? this.toastBg,
      toastAction: toastAction ?? this.toastAction,
      shadowColor: shadowColor ?? this.shadowColor,
    );
  }

  @override
  CulinaryColors lerp(ThemeExtension<CulinaryColors>? other, double t) {
    if (other is! CulinaryColors) return this;
    return CulinaryColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      card: Color.lerp(card, other.card, t)!,
      surfaceLow: Color.lerp(surfaceLow, other.surfaceLow, t)!,
      surfaceContainer:
          Color.lerp(surfaceContainer, other.surfaceContainer, t)!,
      surfaceHigh: Color.lerp(surfaceHigh, other.surfaceHigh, t)!,
      blushTint: Color.lerp(blushTint, other.blushTint, t)!,
      onBlushTint: Color.lerp(onBlushTint, other.onBlushTint, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      terracotta: Color.lerp(terracotta, other.terracotta, t)!,
      onTerracotta: Color.lerp(onTerracotta, other.onTerracotta, t)!,
      terracottaDeep: Color.lerp(terracottaDeep, other.terracottaDeep, t)!,
      olive: Color.lerp(olive, other.olive, t)!,
      onOlive: Color.lerp(onOlive, other.onOlive, t)!,
      oliveTint: Color.lerp(oliveTint, other.oliveTint, t)!,
      onOliveTint: Color.lerp(onOliveTint, other.onOliveTint, t)!,
      toastBg: Color.lerp(toastBg, other.toastBg, t)!,
      toastAction: Color.lerp(toastAction, other.toastAction, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
    );
  }
}

extension CulinaryThemeX on BuildContext {
  CulinaryColors get culinary =>
      Theme.of(this).extension<CulinaryColors>() ?? CulinaryColors.light;
}

class AppTheme {
  static ThemeData light() => _build(Brightness.light, CulinaryColors.light);
  static ThemeData dark() => _build(Brightness.dark, CulinaryColors.dark);

  static ThemeData _build(Brightness brightness, CulinaryColors c) {
    final isLight = brightness == Brightness.light;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.terracotta,
      onPrimary: c.onTerracotta,
      primaryContainer: c.blushTint,
      onPrimaryContainer: c.onBlushTint,
      secondary: c.olive,
      onSecondary: c.onOlive,
      secondaryContainer: c.oliveTint,
      onSecondaryContainer: c.onOliveTint,
      tertiary: c.olive,
      onTertiary: c.onOlive,
      tertiaryContainer: c.oliveTint,
      onTertiaryContainer: c.onOliveTint,
      error: isLight ? const Color(0xFFBA1A1A) : const Color(0xFFFFB4AB),
      onError: isLight ? Colors.white : const Color(0xFF690005),
      errorContainer:
          isLight ? const Color(0xFFFFDAD6) : const Color(0xFF93000A),
      onErrorContainer:
          isLight ? const Color(0xFF93000A) : const Color(0xFFFFDAD6),
      surface: c.canvas,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      outline: c.textMuted,
      outlineVariant: c.border,
      surfaceContainerLowest: c.card,
      surfaceContainerLow: c.surfaceLow,
      surfaceContainer: c.surfaceContainer,
      surfaceContainerHigh: c.surfaceHigh,
      surfaceContainerHighest: c.surfaceHigh,
      inverseSurface: c.toastBg,
      onInverseSurface: const Color(0xFFF8EFED),
      inversePrimary: const Color(0xFFFFB5A0),
    );

    final baseText = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData(brightness: brightness).textTheme,
    ).apply(
      bodyColor: c.textPrimary,
      displayColor: c.textPrimary,
    );

    final textTheme = baseText.copyWith(
      displayLarge: GoogleFonts.newsreader(
        fontSize: 40,
        height: 48 / 40,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.8,
        color: c.textPrimary,
      ),
      displayMedium: GoogleFonts.newsreader(
        fontSize: 36,
        height: 42 / 36,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.6,
        color: c.textPrimary,
      ),
      headlineLarge: GoogleFonts.newsreader(
        fontSize: 32,
        height: 38 / 32,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.32,
        color: c.textPrimary,
      ),
      headlineMedium: GoogleFonts.newsreader(
        fontSize: 24,
        height: 30 / 24,
        fontWeight: FontWeight.w600,
        color: c.textPrimary,
      ),
      headlineSmall: GoogleFonts.newsreader(
        fontSize: 20,
        height: 26 / 20,
        fontWeight: FontWeight.w600,
        color: c.textPrimary,
      ),
      titleLarge: GoogleFonts.newsreader(
        fontSize: 20,
        height: 26 / 20,
        fontWeight: FontWeight.w600,
        color: c.textPrimary,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        height: 22 / 16,
        fontWeight: FontWeight.w700,
        color: c.textPrimary,
      ),
      titleSmall: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
        color: c.textPrimary,
      ),
      bodyLarge: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
        color: c.textPrimary,
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
        color: c.textPrimary,
      ),
      bodySmall: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w400,
        color: c.textSecondary,
      ),
      labelLarge: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w600,
        color: c.textSecondary,
      ),
      labelMedium: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w600,
        color: c.textSecondary,
      ),
      labelSmall: GoogleFonts.plusJakartaSans(
        fontSize: 11,
        height: 14 / 11,
        fontWeight: FontWeight.w600,
        color: c.textMuted,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.canvas,
      textTheme: textTheme,
      extensions: [c],
      appBarTheme: AppBarTheme(
        backgroundColor: c.canvas,
        foregroundColor: c.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.newsreader(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: c.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: c.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.border, width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surfaceLow,
        selectedColor: c.blushTint,
        side: BorderSide(color: c.border),
        shape: const StadiumBorder(),
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: c.textSecondary,
        ),
        secondaryLabelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: c.onBlushTint,
        ),
        checkmarkColor: c.terracotta,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(44, 44),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.terracotta,
          foregroundColor: c.onTerracotta,
          minimumSize: const Size(0, 46),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.textPrimary,
          side: BorderSide(color: c.border),
          minimumSize: const Size(0, 44),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceLow,
        hintStyle: TextStyle(color: c.textMuted, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.terracotta, width: 1.8),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.blushTint,
        elevation: 0,
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? c.terracotta : c.textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? c.terracotta : c.textMuted,
            size: 24,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.toastBg,
        contentTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: const Color(0xFFF8EFED),
        ),
        actionTextColor: c.toastAction,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: DividerThemeData(color: c.border, thickness: 1),
    );
  }
}
