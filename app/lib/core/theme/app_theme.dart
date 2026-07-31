import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Light mode tokens
  static const lightBg = Color(0xFFFFFFFF);
  static const lightFg = Color(0xFF111111);
  static const lightFgMuted = Color(0xFF6B7280);
  static const lightFgSubtle = Color(0xFF9CA3AF);
  static const lightBorder = Color(0xFFE5E7EB);
  static const lightSurface = Color(0xFFF9FAFB);
  static const lightAccent = Color(0xFF16A34A);
  static const lightBubbleUserBg = Color(0xFF111111);
  static const lightBubbleUserFg = Color(0xFFFFFFFF);

  // Dark mode tokens
  static const darkBg = Color(0xFF0D0D0D);
  static const darkFg = Color(0xFFF0F0F0);
  static const darkFgMuted = Color(0xFF9CA3AF);
  static const darkFgSubtle = Color(0xFF6B7280);
  static const darkBorder = Color(0xFF1F2937);
  static const darkSurface = Color(0xFF111827);
  static const darkAccent = Color(0xFF22C55E);
  static const darkBubbleUserBg = Color(0xFFF0F0F0);
  static const darkBubbleUserFg = Color(0xFF0D0D0D);

  static ThemeData get lightTheme {
    final textTheme = GoogleFonts.jetBrainsMonoTextTheme().apply(
      bodyColor: lightFg,
      displayColor: lightFg,
    );

    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBg,
      primaryColor: lightAccent,
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        surface: lightSurface,
        onSurface: lightFg,
        primary: lightAccent,
        onPrimary: Colors.white,
        outline: lightBorder,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: lightBg,
        foregroundColor: lightFg,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: const Border(
          bottom: BorderSide(color: lightBorder, width: 1),
        ),
        titleTextStyle: GoogleFonts.jetBrainsMono(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: lightFg,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: GoogleFonts.jetBrainsMono(color: lightFgMuted, fontSize: 13),
        floatingLabelStyle: GoogleFonts.jetBrainsMono(color: lightAccent),
        helperStyle: GoogleFonts.jetBrainsMono(color: lightFgSubtle, fontSize: 11),
        errorStyle: GoogleFonts.jetBrainsMono(color: Colors.red, fontSize: 11),
        hintStyle: GoogleFonts.jetBrainsMono(color: lightFgSubtle),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: lightBorder, width: 2),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: lightAccent, width: 2),
        ),
        errorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.red, width: 2),
        ),
        focusedErrorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.red, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: lightFg,
          foregroundColor: lightBg,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: GoogleFonts.jetBrainsMono(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: lightAccent,
          textStyle: GoogleFonts.jetBrainsMono(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: lightBorder, width: 1),
          borderRadius: BorderRadius.circular(12),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: lightSurface,
        labelStyle: GoogleFonts.jetBrainsMono(color: lightFg, fontSize: 11),
        side: const BorderSide(color: lightBorder),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: lightBg,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: lightBorder, width: 1),
          borderRadius: BorderRadius.circular(16),
        ),
        titleTextStyle: GoogleFonts.jetBrainsMono(
          color: lightFg,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
        contentTextStyle: GoogleFonts.jetBrainsMono(
          color: lightFgMuted,
          fontSize: 13,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: lightSurface,
        contentTextStyle: GoogleFonts.jetBrainsMono(color: lightFg, fontSize: 12),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: lightBorder),
          borderRadius: BorderRadius.circular(8),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: lightAccent,
        linearTrackColor: lightSurface,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: lightFg,
          borderRadius: BorderRadius.circular(6),
        ),
        textStyle: GoogleFonts.jetBrainsMono(color: lightBg, fontSize: 11),
      ),
      dividerTheme: const DividerThemeData(
        color: lightBorder,
        thickness: 1,
        space: 1,
      ),
    );
  }

  static ThemeData get darkTheme {
    final textTheme = GoogleFonts.jetBrainsMonoTextTheme().apply(
      bodyColor: darkFg,
      displayColor: darkFg,
    );

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBg,
      primaryColor: darkAccent,
      useMaterial3: true,
      colorScheme: const ColorScheme.dark(
        surface: darkSurface,
        onSurface: darkFg,
        primary: darkAccent,
        onPrimary: darkBg,
        outline: darkBorder,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: darkBg,
        foregroundColor: darkFg,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: const Border(
          bottom: BorderSide(color: darkBorder, width: 1),
        ),
        titleTextStyle: GoogleFonts.jetBrainsMono(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: darkFg,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: GoogleFonts.jetBrainsMono(color: darkFgMuted, fontSize: 13),
        floatingLabelStyle: GoogleFonts.jetBrainsMono(color: darkAccent),
        helperStyle: GoogleFonts.jetBrainsMono(color: darkFgSubtle, fontSize: 11),
        errorStyle: GoogleFonts.jetBrainsMono(color: Colors.redAccent, fontSize: 11),
        hintStyle: GoogleFonts.jetBrainsMono(color: darkFgSubtle),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: darkBorder, width: 2),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: darkAccent, width: 2),
        ),
        errorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.redAccent, width: 2),
        ),
        focusedErrorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.redAccent, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: darkFg,
          foregroundColor: darkBg,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: GoogleFonts.jetBrainsMono(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: darkAccent,
          textStyle: GoogleFonts.jetBrainsMono(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: darkBorder, width: 1),
          borderRadius: BorderRadius.circular(12),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: darkSurface,
        labelStyle: GoogleFonts.jetBrainsMono(color: darkFg, fontSize: 11),
        side: const BorderSide(color: darkBorder),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: darkBg,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: darkBorder, width: 1),
          borderRadius: BorderRadius.circular(16),
        ),
        titleTextStyle: GoogleFonts.jetBrainsMono(
          color: darkFg,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
        contentTextStyle: GoogleFonts.jetBrainsMono(
          color: darkFgMuted,
          fontSize: 13,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: darkSurface,
        contentTextStyle: GoogleFonts.jetBrainsMono(color: darkFg, fontSize: 12),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: darkBorder),
          borderRadius: BorderRadius.circular(8),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: darkAccent,
        linearTrackColor: darkSurface,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: darkSurface,
          border: Border.all(color: darkBorder),
          borderRadius: BorderRadius.circular(6),
        ),
        textStyle: GoogleFonts.jetBrainsMono(color: darkFg, fontSize: 11),
      ),
      dividerTheme: const DividerThemeData(
        color: darkBorder,
        thickness: 1,
        space: 1,
      ),
    );
  }
}

/// Convenience extension to access CCAI design tokens from any [ThemeData].
///
/// Eliminates the need to re-derive brightness-dependent colors in every
/// widget's build method.
extension CcaiThemeExtension on ThemeData {
  bool get _isDark => brightness == Brightness.dark;

  /// Muted foreground — secondary text, descriptions.
  Color get fgMuted => _isDark ? AppTheme.darkFgMuted : AppTheme.lightFgMuted;

  /// Subtle foreground — tertiary text, hints, placeholders.
  Color get fgSubtle => _isDark ? AppTheme.darkFgSubtle : AppTheme.lightFgSubtle;

  /// Primary accent — emerald green.
  Color get accent => _isDark ? AppTheme.darkAccent : AppTheme.lightAccent;

  /// Faint border/divider color.
  Color get fgFaint => _isDark ? const Color(0xFF374151) : const Color(0xFFD1D5DB);

  /// User chat bubble background.
  Color get bubbleUserBg => _isDark ? AppTheme.darkBubbleUserBg : AppTheme.lightBubbleUserBg;

  /// User chat bubble foreground (text).
  Color get bubbleUserFg => _isDark ? AppTheme.darkBubbleUserFg : AppTheme.lightBubbleUserFg;
}
