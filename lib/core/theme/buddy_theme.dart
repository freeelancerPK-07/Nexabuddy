import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BuddyColors {
  BuddyColors._();

  // Core palette matched to the Nexa Buddy mockup
  static const Color creamBackground = Color(0xFFFAF6F0);
  static const Color warmCream = Color(0xFFF6F0E7);
  static const Color sheetWhite = Color(0xFFFCFAF7);
  static const Color taupeBackdrop = Color(0xFFCDC4BF);
  static const Color taupeDark = Color(0xFFBDB3AD);

  // Brand accents
  static const Color navy = Color(0xFF1D2A4A);
  static const Color navyPressed = Color(0xFF141E36);
  static const Color lavenderGlow = Color(0xFFDCD3F2);
  static const Color lavenderSoft = Color(0xFFEDE8F8);

  // Text & borders
  static const Color textPrimary = Color(0xFF1B1E28);
  static const Color textSecondary = Color(0xFF5F636E);
  static const Color textMuted = Color(0xFF8C8984);
  static const Color border = Color(0xFFE0D9D0);
  static const Color borderStrong = Color(0xFFCBC3B8);

  // Status
  static const Color success = Color(0xFF2E8B57);
  static const Color warning = Color(0xFFD98A2B);
}

class BuddyAssets {
  BuddyAssets._();

  // Branding
  static const String logoMark = 'assets/branding/buddy_logo_mark.png';
  static const String logoWordmark = 'assets/branding/logo_wordmark.png';

  // Onboarding
  static const String connectPortrait =
      'assets/images/onboarding/buddy_connect_portrait.jpg';
  static const String launchVideo = 'assets/videos/buddy_launch.mp4';

  // Hardware product renders
  static const String lifestyleBeige =
      'assets/images/products/desktop-beige-lifestyle.jpg';
  static const String frontBeige =
      'assets/images/products/buddy_front_beige.png';
  static const String lifestyleCharcoal =
      'assets/images/products/desktop-charcoal-lifestyle.jpg';
  static const String hingeBeigeLifestyle =
      'assets/images/products/hinge-beige-lifestyle.jpg';
  static const String hingeCharcoalLifestyle =
      'assets/images/products/hinge-charcoal-lifestyle.jpg';
}

class BuddyTheme {
  BuddyTheme._();

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: BuddyColors.creamBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: BuddyColors.navy,
        brightness: Brightness.light,
        primary: BuddyColors.navy,
        surface: BuddyColors.sheetWhite,
      ),
    );

    final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme);

    return base.copyWith(
      textTheme: textTheme.copyWith(
        headlineMedium: GoogleFonts.plusJakartaSans(
          color: BuddyColors.textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w700,
          height: 1.25,
          letterSpacing: -0.6,
        ),
        titleLarge: GoogleFonts.plusJakartaSans(
          color: BuddyColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          height: 1.25,
          letterSpacing: -0.35,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          color: BuddyColors.textSecondary,
          fontSize: 14,
          height: 1.5,
        ),
        bodySmall: GoogleFonts.plusJakartaSans(
          color: BuddyColors.textMuted,
          fontSize: 12.5,
          height: 1.4,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: BuddyColors.textPrimary,
        centerTitle: true,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          color: BuddyColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.25,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: BuddyColors.navy,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(double.infinity, 54),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: BuddyColors.navy,
          side: const BorderSide(color: BuddyColors.borderStrong, width: 1.2),
          minimumSize: const Size(double.infinity, 54),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
    );
  }
}
