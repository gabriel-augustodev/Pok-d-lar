import 'package:flutter/material.dart';

class AppTheme {
  // Cores da Pokédex
  static const Color pokedexRed = Color(0xFFDC0A2D);
  static const Color pokedexDarkRed = Color(0xFFB10D2A);
  static const Color pokedexLightBlue = Color(0xFF30A7D7);
  static const Color pokedexYellow = Color(0xFFFFCB05);
  static const Color pokedexGray = Color(0xFF9199A1);
  static const Color white = Colors.white;
  static const Color black26 = Colors.black26;
  static const Color grey700 = Color(0xFF616161);

  static const Color darkBackground = Color(0xFF1A1C20);
  static const Color darkCard = Color(0xFF252830);

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      primarySwatch: Colors.red,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      scaffoldBackgroundColor: pokedexRed,
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primarySwatch: Colors.red,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      scaffoldBackgroundColor: pokedexDarkRed,
    );
  }
}
