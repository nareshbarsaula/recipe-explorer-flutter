import 'package:material_ui/material_ui.dart';

const Color inkGreen = Color(0xFF173B32);
const Color leafGreen = Color(0xFF47765E);
const Color saffron = Color(0xFFE7A94B);
const Color warmCream = Color(0xFFFBF7EF);
const Color softRose = Color(0xFFF3E9DF);

ThemeData buildAppTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: inkGreen,
    primary: inkGreen,
    secondary: saffron,
    surface: warmCream,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: warmCream,
    appBarTheme: const AppBarTheme(
      backgroundColor: warmCream,
      foregroundColor: inkGreen,
      centerTitle: false,
      elevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: saffron.withValues(alpha: 0.25),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
    ),
  );
}
