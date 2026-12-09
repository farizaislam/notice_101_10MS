import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/notices/presentation/notices_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: NoticeBoardApp()));
}

class NoticeBoardApp extends StatelessWidget {
  const NoticeBoardApp({super.key});

  static const Color _brandPrimary = Color(0xFF0891B2);
  static const Color _brandContainer = Color(0xFFE6F6FA);
  static const Color _brandDarkText = Color(0xFF0F2530);
  static const Color _brandError = Color(0xFFE5484D);

  @override
  Widget build(BuildContext context) {
    final lightScheme = ColorScheme.fromSeed(
      seedColor: _brandPrimary,
      brightness: Brightness.light,
      primary: _brandPrimary,
      primaryContainer: _brandContainer,
      onPrimaryContainer: _brandDarkText,
      error: _brandError,
    );

    final darkScheme = ColorScheme.fromSeed(
      seedColor: _brandPrimary,
      brightness: Brightness.dark,
      primary: _brandPrimary,
      error: _brandError,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Notice 101',
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: lightScheme,
        scaffoldBackgroundColor: lightScheme.surface,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: darkScheme,
        scaffoldBackgroundColor: darkScheme.surface,
      ),
      home: const NoticesScreen(),
    );
  }
}
