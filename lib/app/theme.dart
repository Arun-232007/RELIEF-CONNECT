import 'package:flutter/material.dart';

class ReliefConnectTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1976D2)),
      scaffoldBackgroundColor: const Color(0xFFF5F9FF),
    );
  }
}
