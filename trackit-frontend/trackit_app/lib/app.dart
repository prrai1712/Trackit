import 'package:flutter/material.dart';
import 'router.dart';
import 'themes/light_theme.dart';
import 'themes/dark_theme.dart';

class TrackitApp extends StatefulWidget {
  const TrackitApp({super.key});

  @override
  State<TrackitApp> createState() => _TrackitAppState();
}

class _TrackitAppState extends State<TrackitApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: "Trackit",
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: _themeMode,
      routerConfig: router,
    );
  }
}
