import 'package:flutter/material.dart';

class AppTheme {
  // ponytail: Minimal material 3 dark theme
  static ThemeData get darkTheme => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.dark),
    useMaterial3: true,
  );
}
