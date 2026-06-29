import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark; // Default to Dark as requested

  ThemeMode get themeMode => _themeMode;

  bool get isDarkMode => _themeMode == ThemeMode.dark;

  void toggleTheme(bool isOn) {
    _themeMode = isOn ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  // --- SHARED THEME PROPERTIES ---
  static const _pageTransitionsTheme = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    },
  );

  static final _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(24),
  );

  // --- LIGHT THEME (Existing) ---
  static final lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: const Color(0xFF4CAF50),
    scaffoldBackgroundColor: const Color(0xFFF9F7F3),
    colorScheme: ColorScheme.fromSwatch().copyWith(
      primary: const Color(0xFF4CAF50),
      secondary: const Color(0xFF1B5E20),
      surface: const Color(0xFFFFFFFF),
      onSurface: const Color(0xFF1B5E20),
      background: const Color(0xFFF9F7F3),
    ),
    fontFamily: 'Roboto',
    useMaterial3: true,
    pageTransitionsTheme: _pageTransitionsTheme,
    // cardTheme: CardTheme(shape: _shape, elevation: 0),
    // dialogTheme: DialogTheme(shape: _shape),
    bottomSheetTheme: BottomSheetThemeData(shape: _shape),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: Color(0xFF1B5E20)),
      titleTextStyle: TextStyle(
        color: Color(0xFF1B5E20),
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: Color(0xFF1B5E20)),
      titleLarge: TextStyle(
        color: Color(0xFF1B5E20),
        fontWeight: FontWeight.bold,
      ),
      bodySmall: TextStyle(color: Color(0xFF8D6E63)),
    ),
  );

  // --- DARK THEME (New Design Language) ---
  static final darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: const Color(0xFF4ADE80), // Vibrant Green
    scaffoldBackgroundColor: const Color(0xFF0D120E), // Deep Forest Black
    colorScheme: ColorScheme.dark(
      primary: const Color(0xFF4ADE80),
      secondary: const Color(0xFF2E7D32),
      surface: const Color(0xFF1A201B), // Dark Moss Card
      onSurface: const Color(0xFFE0E0E0), // White/Grey Text
      background: const Color(0xFF0D120E),
      onBackground: const Color(0xFFFFFFFF),
    ),
    fontFamily: 'Roboto',
    useMaterial3: true,
    pageTransitionsTheme: _pageTransitionsTheme,
    // cardTheme: CardTheme(shape: _shape, elevation: 0),
    // dialogTheme: DialogTheme(shape: _shape),
    bottomSheetTheme: BottomSheetThemeData(shape: _shape),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: Color(0xFFE0E0E0)),
      titleLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      bodySmall: TextStyle(color: Color(0xFFA1A1AA)), // Light Grey
    ),
  );
}
