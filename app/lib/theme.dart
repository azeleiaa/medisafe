import 'package:flutter/material.dart';

// Biru navy dimudakan sesuai revisi desain (#1C3553 / #2C4E7A).
const navy = Color(0xFF1C3553);
const navy2 = Color(0xFF2C4E7A);
const teal = Color(0xFF0E9384);
const bgSoft = Color(0xFFF3F5F7);

ThemeData temaMediSafe() {
  final skema = ColorScheme.fromSeed(seedColor: navy).copyWith(
    primary: navy,
    secondary: teal,
    surface: Colors.white,
  );
  return ThemeData(
    colorScheme: skema,
    useMaterial3: true,
    scaffoldBackgroundColor: bgSoft,
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(
      backgroundColor: navy,
      foregroundColor: Colors.white,
      centerTitle: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    ),
    chipTheme: const ChipThemeData(
      shape: StadiumBorder(),
      labelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
    ),
  );
}

Color warnaStatus(String status) {
  switch (status) {
    case 'taken':
      return const Color(0xFF16A34A);
    case 'late':
    case 'missed':
      return const Color(0xFFDC2626);
    default:
      return const Color(0xFF475569);
  }
}

Color latarStatus(String status) {
  switch (status) {
    case 'taken':
      return const Color(0xFFDCFCE7);
    case 'late':
    case 'missed':
      return const Color(0xFFFEE2E2);
    default:
      return const Color(0xFFE2E8F0);
  }
}

String labelStatus(String status) {
  switch (status) {
    case 'taken':
      return 'Tepat Waktu';
    case 'late':
      return 'Terlewat (tetap diminum)';
    case 'missed':
      return 'Terlewat';
    default:
      return 'Belum Diminum';
  }
}
