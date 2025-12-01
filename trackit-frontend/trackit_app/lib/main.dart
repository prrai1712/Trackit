import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'router.dart';
import 'themes/app_theme.dart';
import 'themes/theme_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const TrackitApp(),
    ),
  );
}

class TrackitApp extends StatelessWidget {
  const TrackitApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp.router(
      title: "TrackIt",
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeProvider.themeMode,
    );
  }
}
