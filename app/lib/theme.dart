import 'package:flutter/material.dart';

// Palet desain baru (diambil langsung dari design/*.png).
const teal = Color(0xFF0D6E6E);
const tealSoft = Color(0xFFE3F2F1);
const tealDeepText = Color(0xFF003737);
const bgSoft = Color(0xFFF6F8F7);
const ink = Color(0xFF191C1C);
const inkSoft = Color(0xFF5C5F5E);
const inkMuted = Color(0xFF8A8C8C);
const line = Color(0xFFE1E3E2);
const chipNeutral = Color(0xFFEFF1F0);
const chipNeutralText = Color(0xFF444747);
const successBg = Color(0xFFE6F7EF);
const successText = Color(0xFF005231);
const dangerBg = Color(0xFFFFEDEB);
const dangerText = Color(0xFF910817);
const warnBg = Color(0xFFFFEDE4);
const warnBorder = Color(0xFFFFB783);
const warnText = Color(0xFF713700);
const warnIcon = Color(0xFFE67E22);
const greenBar = Color(0xFF279E68);

ThemeData temaMediSafe() {
  final skema = ColorScheme.fromSeed(seedColor: teal).copyWith(
    primary: teal,
    secondary: teal,
    surface: Colors.white,
    error: dangerText,
  );
  return ThemeData(
    colorScheme: skema,
    useMaterial3: true,
    scaffoldBackgroundColor: bgSoft,
    fontFamily: 'PlusJakartaSans',
    splashFactory: InkSparkle.splashFactory,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: teal,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 46),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: ink,
      contentTextStyle: TextStyle(color: Colors.white, fontSize: 13),
      actionTextColor: Color(0xFF9AD6D6),
    ),
  );
}

/// Dekorasi kartu putih standar desain baru.
BoxDecoration kartuPutih({double radius = 16}) => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: line),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0A000000),
          blurRadius: 10,
          offset: Offset(0, 2),
        ),
      ],
    );
