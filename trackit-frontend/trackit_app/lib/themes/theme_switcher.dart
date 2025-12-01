import 'package:flutter/material.dart';

class ThemeSwitcher extends InheritedWidget {
  final bool isDark;
  final Function toggleTheme;

  const ThemeSwitcher({
    super.key,
    required this.isDark,
    required this.toggleTheme,
    required super.child,
  });

  static ThemeSwitcher of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ThemeSwitcher>()!;
  }

  @override
  bool updateShouldNotify(covariant ThemeSwitcher oldWidget) {
    return oldWidget.isDark != isDark;
  }
}
