import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/splash_screen.dart';
import 'services/settings_service.dart';

class DemNgayHetYeuApp extends StatelessWidget {
  const DemNgayHetYeuApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF2D9CDB);

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: SettingsService.themeMode,
      builder: (context, themeMode, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Dem Ngay Het Yeu',
          themeMode: themeMode,
          theme: _buildLightTheme(seedColor),
          darkTheme: _buildDarkTheme(seedColor),
          home: const SplashScreen(),
        );
      },
    );
  }

  ThemeData _buildLightTheme(Color seedColor) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF6F7FB),
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: seedColor,
            brightness: Brightness.light,
          ).copyWith(
            primary: seedColor,
            secondary: const Color(0xFF00897B),
            surface: const Color(0xFFE9ECF2),
          ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF16181D),
        centerTitle: false,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: seedColor,
        foregroundColor: Colors.white,
      ),
      inputDecorationTheme: _inputDecorationTheme(
        fillColor: Colors.white,
        focusedColor: seedColor,
      ),
    );
  }

  ThemeData _buildDarkTheme(Color seedColor) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0F1117),
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: seedColor,
            brightness: Brightness.dark,
          ).copyWith(
            primary: seedColor,
            secondary: const Color(0xFF4ECDC4),
            surface: const Color(0xFF25262B),
          ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF3D3D43),
        centerTitle: false,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: seedColor,
        foregroundColor: Colors.white,
      ),
      inputDecorationTheme: _inputDecorationTheme(
        fillColor: const Color(0xFF181B23),
        focusedColor: seedColor,
      ),
    );
  }

  InputDecorationTheme _inputDecorationTheme({
    required Color fillColor,
    required Color focusedColor,
  }) {
    return InputDecorationTheme(
      filled: true,
      fillColor: fillColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: focusedColor),
      ),
    );
  }
}
