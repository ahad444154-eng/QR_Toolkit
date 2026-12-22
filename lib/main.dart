
import 'package:flutter/material.dart';
import 'splash_screen.dart';
import 'app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load saved theme before starting app
  await loadAppTheme();

  runApp(const QRToolkitApp());
}

class QRToolkitApp extends StatelessWidget {
  const QRToolkitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeMode,
      builder: (context, currentMode, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'QR Toolkit',

          themeMode: currentMode,

          // LIGHT THEME
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF7F8FC),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF2864E8),
              brightness: Brightness.light,
            ),
          ),

          // DARK THEME
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF121212),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF2864E8),
              brightness: Brightness.dark,
            ),
          ),

          home: const SplashScreen(),
        );
      },
    );
  }
}
