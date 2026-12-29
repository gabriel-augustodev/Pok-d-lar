import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }

  Future<void> _loadThemePreference() async {
    final saved = await StorageService.loadDarkMode();
    if (saved != null && mounted) {
      setState(() {
        _themeMode = saved ? ThemeMode.dark : ThemeMode.light;
      });
    }
  }

  void _toggleTheme(bool currentlyDark) {
    final nextDark = !currentlyDark;
    setState(() {
      _themeMode = nextDark ? ThemeMode.dark : ThemeMode.light;
    });
    StorageService.saveDarkMode(nextDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PokeDólar - Pokédex',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: HomeScreen(onToggleTheme: _toggleTheme),
      debugShowCheckedModeBanner: false,
    );
  }
}
