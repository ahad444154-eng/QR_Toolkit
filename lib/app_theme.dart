
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

final ValueNotifier<ThemeMode> appThemeMode =
ValueNotifier<ThemeMode>(ThemeMode.light);

// App start par saved theme load karega
Future<void> loadAppTheme() async {
  final prefs = await SharedPreferences.getInstance();

  final isDark = prefs.getBool('isDarkMode') ?? false;

  appThemeMode.value =
  isDark ? ThemeMode.dark : ThemeMode.light;
}

// Theme change aur save karega
Future<void> setAppTheme(bool isDark) async {
  appThemeMode.value =
  isDark ? ThemeMode.dark : ThemeMode.light;

  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('isDarkMode', isDark);
}
