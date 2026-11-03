import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ─────────────────────────────────────────────
/// Color Palette
/// ─────────────────────────────────────────────
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF2E7D32);
  static const Color primaryLight = Color(0xFF81C784);
  static const Color primaryDark = Color(0xFF1B5E20);

  static const Color secondary = Color(0xFFFFC107);

  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF1F8E9);
  static const Color scaffoldBackground = Color(0xFFF5F5F5);

  static const Color border = Color(0xFFE0E0E0);
  static const Color divider = Color(0xFFEEEEEE);

  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFB8C00);
  static const Color error = Color(0xFFE53935);
  static const Color info = Color(0xFF2196F3);

  static const Color available = Color(0xFF4CAF50);
  static const Color booked = Color(0xFFE53935);
  static const Color pending = Color(0xFFFB8C00);
  static const Color completed = Color(0xFF2196F3);
}

/// ─────────────────────────────────────────────
/// Spacing
/// ─────────────────────────────────────────────
class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double xxxl = 48.0;

  static const double pagePadding = 16.0;
  static const double cardPadding = 16.0;
  static const double cardGap = 12.0;
  static const double sectionGap = 24.0;
}

/// ─────────────────────────────────────────────
/// Radius
/// ─────────────────────────────────────────────
class AppRadius {
  AppRadius._();

  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double button = 14.0;
  static const double card = 16.0;

  static BorderRadius get smallBR => BorderRadius.circular(sm);
  static BorderRadius get mediumBR => BorderRadius.circular(md);
  static BorderRadius get largeBR => BorderRadius.circular(lg);
  static BorderRadius get cardBR => BorderRadius.circular(card);
  static BorderRadius get buttonBR => BorderRadius.circular(button);
}

/// ─────────────────────────────────────────────
/// Font Sizes
/// ─────────────────────────────────────────────
class AppFontSize {
  AppFontSize._();

  static const double appName = 28.0;
  static const double screenTitle = 24.0;
  static const double sectionTitle = 20.0;
  static const double cardTitle = 18.0;
  static const double buttonText = 18.0;
  static const double body = 16.0;
  static const double secondary = 14.0;
  static const double caption = 12.0;
}

/// ─────────────────────────────────────────────
/// Elevation
/// ─────────────────────────────────────────────
class AppElevation {
  AppElevation._();

  static const double none = 0.0;
  static const double card = 2.0;
  static const double raised = 4.0;
  static const double dialog = 8.0;
}

/// ─────────────────────────────────────────────
/// Component Sizes
/// ─────────────────────────────────────────────
class AppSize {
  AppSize._();

  static const double buttonHeight = 56.0;
  static const double minTouchTarget = 48.0;
  static const double iconSize = 24.0;
  static const double iconSizeLg = 32.0;
}

/// ─────────────────────────────────────────────
/// Text Styles
/// ─────────────────────────────────────────────
class AppTextStyles {
  AppTextStyles._();

  static TextStyle get appName => GoogleFonts.notoSansGujarati(
        fontSize: AppFontSize.appName,
        fontWeight: FontWeight.w700,
        color: AppColors.primary,
      );

  static TextStyle get screenTitle => GoogleFonts.notoSansGujarati(
        fontSize: AppFontSize.screenTitle,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      );

  static TextStyle get sectionTitle => GoogleFonts.notoSansGujarati(
        fontSize: AppFontSize.sectionTitle,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  static TextStyle get cardTitle => GoogleFonts.notoSansGujarati(
        fontSize: AppFontSize.cardTitle,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  static TextStyle get buttonText => GoogleFonts.notoSansGujarati(
        fontSize: AppFontSize.buttonText,
        fontWeight: FontWeight.w500,
        color: AppColors.textOnPrimary,
      );

  static TextStyle get buttonTextSecondary =>
      GoogleFonts.notoSansGujarati(
        fontSize: AppFontSize.buttonText,
        fontWeight: FontWeight.w500,
        color: AppColors.primary,
      );

  static TextStyle get body => GoogleFonts.notoSansGujarati(
        fontSize: AppFontSize.body,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
      );

  static TextStyle get secondaryText => GoogleFonts.notoSansGujarati(
        fontSize: AppFontSize.secondary,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
      );

  static TextStyle get caption => GoogleFonts.notoSansGujarati(
        fontSize: AppFontSize.caption,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
      );
}

/// ─────────────────────────────────────────────
/// App Theme
/// ─────────────────────────────────────────────
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.scaffoldBackground,

      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.textOnPrimary,
        secondary: AppColors.secondary,
        onSecondary: AppColors.textPrimary,
        surface: AppColors.background,
        onSurface: AppColors.textPrimary,
        error: AppColors.error,
        onError: AppColors.textOnPrimary,
      ),

      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
        titleTextStyle: GoogleFonts.notoSansGujarati(
          fontSize: AppFontSize.sectionTitle,
          fontWeight: FontWeight.w600,
          color: AppColors.textOnPrimary,
        ),
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.background,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        selectedLabelStyle: GoogleFonts.notoSansGujarati(
          fontSize: AppFontSize.caption,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.notoSansGujarati(
          fontSize: AppFontSize.caption,
          fontWeight: FontWeight.w400,
        ),
        elevation: AppElevation.raised,
        showUnselectedLabels: true,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textOnPrimary,
          minimumSize: const Size(
            double.infinity,
            AppSize.buttonHeight,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.buttonBR,
          ),
          textStyle: GoogleFonts.notoSansGujarati(
            fontSize: AppFontSize.buttonText,
            fontWeight: FontWeight.w500,
          ),
          elevation: AppElevation.card,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(
            double.infinity,
            AppSize.buttonHeight,
          ),
          side: const BorderSide(
            color: AppColors.primary,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.buttonBR,
          ),
          textStyle: GoogleFonts.notoSansGujarati(
            fontSize: AppFontSize.buttonText,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(
            AppSize.minTouchTarget,
            AppSize.minTouchTarget,
          ),
          textStyle: GoogleFonts.notoSansGujarati(
            fontSize: AppFontSize.body,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),

      cardTheme: CardThemeData(
        color: AppColors.background,
        elevation: AppElevation.card,
        margin: const EdgeInsets.symmetric(
          vertical: AppSpacing.xs,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardBR,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.mediumBR,
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.mediumBR,
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.mediumBR,
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.mediumBR,
          borderSide: const BorderSide(color: AppColors.error),
        ),
        labelStyle: GoogleFonts.notoSansGujarati(
          fontSize: AppFontSize.body,
          color: AppColors.textSecondary,
        ),
        hintStyle: GoogleFonts.notoSansGujarati(
          fontSize: AppFontSize.body,
          color: AppColors.textSecondary,
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: AppSpacing.lg,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.background,
        elevation: AppElevation.dialog,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.largeBR,
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: GoogleFonts.notoSansGujarati(
          fontSize: AppFontSize.body,
          color: AppColors.textOnPrimary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.smallBR,
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}