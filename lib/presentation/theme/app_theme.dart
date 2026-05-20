import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primary =  Color(0xFF1A73E8);
  static const Color secondary = Color(0xFFE4E9EE);
  static const Color background = Color(0xFFF5FAFF);
  static const Color foreground = Color(0xFFFFFFFF);
  static const Color letters = Color(0xFF00658D);
  static const Color footer = Color(0xFF64748B);
  static const Color footerLight = Color(0xFF00658D);
  static const Color objects = Color(0xFF00658D);
  static const Color graphics = Color(0xFF00AEEF);
  static const Color danger = Color(0xFFBA1A1A);
  static const Color input = Color(0xFFEFF4FA);
  static const Color mayusc = Color(0xFF3E4850);
  static const Color dashboardLetters = Color(0xFF00344B);
  static const Color metrica = Color(0xFF0284C7);

  static const Gradient gradienteAzul = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors:[
      Color(0xFF00658D),
      Color(0xFF00AEEF),
    ]
  );

  static const Color primaryDark = Color(0xFF00AEEF);
  static const Color secondaryDark = Color(0xFF1A73E8);
  static const Color backgroudDark = Color(0xFF131B2E);
  static const Color lettersDark = Color(0xFFFFFFFF);
  static const Color letterTitlesDark = Color(0xFF82CFFF);
  static const Color headerDark = Color(0xFF82CFFF);
  static const Color footerDark = Color(0xFF131B2E);
  static const Color foooterDarkIcons = Color(0xFF64748B);
  static const Color footerDarkLIconsLight = Color(0xFF00658D);
  static const Color containerDark = Color(0xFF222A3D);
  static const Color inputDark = Color(0xFF060E20);
  static const Color lettersDarkComponents = Color(0xFF82CFFF);

  static const Gradient gradienteAzulDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors:[
      Color(0xFF82CFFF),
      Color(0xFF00AEEF),
    ]
  );

  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light
    ),
    textTheme: GoogleFonts.poppinsTextTheme(),
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: foreground,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: background,
      ),
    ),

    cardTheme: CardThemeData(
      elevation: 3,
      shadowColor: primary.withValues(alpha: 0.15),
      shape: 
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: graphics,
        foregroundColor: foreground,
        shape: 
          const StadiumBorder(),
        padding: 
          const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
        textStyle: GoogleFonts.poppins(
          fontWeight: FontWeight.w600, fontSize: 15
        ) ,
      )
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: graphics,
        side: const BorderSide(color: graphics, width: 1.5),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
      )
    ),

    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: input,
      contentPadding: 
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: input)
      ),
      focusedBorder: UnderlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: danger),
      ),
      labelStyle: GoogleFonts.poppins(color: Colors.black),
    ),

    chipTheme: ChipThemeData(
      shape: StadiumBorder(
        side: BorderSide(color: primary.withValues(alpha: 0.3))
      ),
      backgroundColor: primary.withValues(alpha: 0.08),
      labelStyle: 
        GoogleFonts.poppins(color: primary, fontWeight: FontWeight.w500),
    ),

    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: primary,
      foregroundColor: foreground,
      elevation: 4,
    ),
  );
}