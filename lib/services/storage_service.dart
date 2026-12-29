import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pokemon_model.dart';

class StorageService {
  static const String _favoritesKey = 'favorite_pokemons';
  static const String _lastRateKey = 'last_dollar_rate';
  static const String _lastPokemonKey = 'last_pokemon';
  static const String _darkModeKey = 'is_dark_mode';

  static Future<List<PokemonModel>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_favoritesKey) ?? [];
    return rawList
        .map((item) => PokemonModel.fromJson(
              json.decode(item) as Map<String, dynamic>,
            ))
        .toList();
  }

  static Future<void> saveFavorites(List<PokemonModel> favorites) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = favorites.map((p) => json.encode(p.toJson())).toList();
    await prefs.setStringList(_favoritesKey, encoded);
  }

  static Future<void> saveLastState(double rate, PokemonModel pokemon) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_lastRateKey, rate);
    await prefs.setString(_lastPokemonKey, json.encode(pokemon.toJson()));
  }

  static Future<({double rate, PokemonModel pokemon})?> loadLastState() async {
    final prefs = await SharedPreferences.getInstance();
    final rate = prefs.getDouble(_lastRateKey);
    final rawPokemon = prefs.getString(_lastPokemonKey);
    if (rate == null || rawPokemon == null) return null;
    try {
      final pokemon = PokemonModel.fromJson(
        json.decode(rawPokemon) as Map<String, dynamic>,
      );
      return (rate: rate, pokemon: pokemon);
    } catch (_) {
      return null;
    }
  }

  static Future<bool?> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey);
  }

  static Future<void> saveDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, isDark);
  }
}
