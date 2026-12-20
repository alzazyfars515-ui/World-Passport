import 'package:flutter/material.dart';

const navy = Color(0xFF10243E);
const gold = Color(0xFFD4AF37);
const paper = Color(0xFFF1F5F9);
const navyLight = Color(0xFF25476A);
const darkPaper = Color(0xFF101827);
const onBrand = Colors.white;
const onBrandMuted = Colors.white70;
const successColor = Colors.green;
const errorColor = Colors.red;

ThemeData buildAppTheme(Brightness brightness) {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: navy, brightness: brightness),
    useMaterial3: true,
    scaffoldBackgroundColor: brightness == Brightness.dark ? darkPaper : paper,
    appBarTheme: const AppBarTheme(backgroundColor: navy, foregroundColor: onBrand),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      bodyMedium: TextStyle(fontSize: 14),
    ),
  );
}
