import 'package:flutter/material.dart';
import 'router.dart';
import 'themes/theme_switcher.dart';  // <-- REQUIRED

void main() {
  runApp(MyRoot());
}

/// ROOT widget that holds the ThemeSwitcher
class MyRoot extends StatefulWidget {
  @override
  State<MyRoot> createState() => _MyRootState();
}

class _MyRootState extends State<MyRoot> {
  bool isDark = false;

  void toggleTheme() {
    setState(() => isDark = !isDark);
  }

  @override
  Widget build(BuildContext context) {
    return ThemeSwitcher(
      isDark: isDark,
      toggleTheme: toggleTheme,
      child: MyApp(isDark: isDark),
    );
  }
}

/// REAL APPLICATION
class MyApp extends StatelessWidget {
  final bool isDark;

  const MyApp({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: router,
      debugShowCheckedModeBanner: false,

      // THEMES
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF8F5F8),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101012),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.greenAccent,
          brightness: Brightness.dark,
        ),
      ),
    );
  }
}
