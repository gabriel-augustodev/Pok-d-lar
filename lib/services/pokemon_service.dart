import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pokemon_model.dart';
import '../utils/constants.dart';
import 'translation_service.dart';

class PokemonService {
  static const Map<String, String> typeTranslations = {
    'normal': 'Normal',
    'fire': 'Fogo',
    'water': 'Água',
    'electric': 'Elétrico',
    'grass': 'Grama',
    'ice': 'Gelo',
    'fighting': 'Lutador',
    'poison': 'Venenoso',
    'ground': 'Terrestre',
    'flying': 'Voador',
    'psychic': 'Psíquico',
    'bug': 'Inseto',
    'rock': 'Pedra',
    'ghost': 'Fantasma',
    'dragon': 'Dragão',
    'dark': 'Sombrio',
    'steel': 'Metálico',
    'fairy': 'Fada',
  };

  static const Map<String, String> _statLabels = {
    'hp': 'HP',
    'attack': 'Ataque',
    'defense': 'Defesa',
    'special-attack': 'Atq. Esp.',
    'special-defense': 'Def. Esp.',
    'speed': 'Velocidade',
  };

  static Future<PokemonModel> getPokemonByRate(double rate) async {
    int pokemonNumber = (rate * 100).round();

    if (pokemonNumber < ApiConstants.minPokemonNumber) {
      pokemonNumber = ApiConstants.minPokemonNumber;
    }
    if (pokemonNumber > ApiConstants.maxPokemonNumber) {
      pokemonNumber = ApiConstants.maxPokemonNumber;
    }

    // Verifica cache local antes de consultar a PokéAPI e APIs de tradução
    final cached = await _getCachedPokemon(pokemonNumber);
    if (cached != null) {
      return cached;
    }

    final results = await Future.wait([
      _fetchPokemonData(pokemonNumber),
      _fetchSpeciesData(pokemonNumber),
    ]);
    final pokemonData = results[0];
    final speciesData = results[1];

    final name = _formatName(pokemonData['name']);
    final type = _formatTypes(pokemonData['types']);
    final imageUrl = _getImageUrl(pokemonData);
    final shinyImageUrl = _getShinyImageUrl(pokemonData);
    final heightMeters = ((pokemonData['height'] as num?)?.toDouble() ?? 0) / 10;
    final weightKg = ((pokemonData['weight'] as num?)?.toDouble() ?? 0) / 10;
    final stats = _parseStats(pokemonData['stats'] as List? ?? []);
    final category = await _getCategory(speciesData);
    final description = await _getDescription(speciesData);

    final model = PokemonModel(
      number: pokemonNumber,
      name: name,
      imageUrl: imageUrl,
      shinyImageUrl: shinyImageUrl,
      type: type,
      category: category,
      description: description,
      heightMeters: heightMeters,
      weightKg: weightKg,
      stats: stats,
    );

    await _cachePokemon(model);
    return model;
  }

  static Future<PokemonModel?> _getCachedPokemon(int number) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('pokemon_cache_$number');
      if (raw == null) return null;
      return PokemonModel.fromJson(json.decode(raw) as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Erro ao ler cache do Pokémon #$number: $e');
      return null;
    }
  }

  static Future<void> _cachePokemon(PokemonModel pokemon) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'pokemon_cache_${pokemon.number}',
        json.encode(pokemon.toJson()),
      );
    } catch (e) {
      debugPrint('Erro ao salvar cache do Pokémon #${pokemon.number}: $e');
    }
  }

  static Future<Map<String, dynamic>> _fetchPokemonData(int number) async {
    final response = await http
        .get(Uri.parse('${ApiConstants.pokeApiBaseUrl}/pokemon/$number'))
        .timeout(ApiConstants.apiTimeout);

    if (response.statusCode != 200) {
      throw Exception('Erro ao carregar Pokémon');
    }
    return json.decode(response.body);
  }

  static Future<Map<String, dynamic>> _fetchSpeciesData(int number) async {
    final response = await http
        .get(Uri.parse(
            '${ApiConstants.pokeApiBaseUrl}/pokemon-species/$number/'))
        .timeout(ApiConstants.apiTimeout);

    if (response.statusCode != 200) {
      throw Exception('Erro ao carregar dados da espécie');
    }
    return json.decode(response.body);
  }

  static String _formatName(dynamic rawName) {
    final name = rawName as String;
    return name[0].toUpperCase() + name.substring(1);
  }

  static String _formatTypes(List<dynamic> types) {
    final typeNames =
        types.map((type) => type['type']['name'].toString()).toList();

    return typeNames
        .map((t) => typeTranslations[t] ?? t[0].toUpperCase() + t.substring(1))
        .join(' / ');
  }

  static String _getImageUrl(Map<String, dynamic> data) {
    return data['sprites']['other']['official-artwork']['front_default'] ??
        data['sprites']['front_default'] ??
        '';
  }

  static String _getShinyImageUrl(Map<String, dynamic> data) {
    return data['sprites']['other']['official-artwork']['front_shiny'] ??
        data['sprites']['front_shiny'] ??
        '';
  }

  static Map<String, int> _parseStats(List<dynamic> rawStats) {
    final stats = <String, int>{};
    for (final item in rawStats) {
      final key = item['stat']?['name']?.toString();
      final value = (item['base_stat'] as num?)?.toInt();
      if (key != null && value != null) {
        stats[_statLabels[key] ?? key] = value;
      }
    }
    return stats;
  }

  static Future<String> _getCategory(Map<String, dynamic> speciesData) async {
    final genera = speciesData['genera'] as List;

    // 1. Tenta português (pt-BR ou pt)
    var genus = genera.firstWhere(
      (g) => g['language']['name'] == 'pt-BR' || g['language']['name'] == 'pt',
      orElse: () => null,
    );

    if (genus != null) {
      String category = genus['genus']
          .toString()
          .replaceAll('Pokémon', '')
          .replaceAll('Pokemon', '')
          .trim();
      category = TranslationService.fixPortugueseSpelling(category);
      return 'Pokémon $category';
    }

    // 2. Tenta inglês (traduzindo com mapeamento local + múltiplas APIs)
    final englishGenus = genera.firstWhere(
      (g) => g['language']['name'] == 'en',
      orElse: () => null,
    );

    if (englishGenus != null) {
      String englishCategory = englishGenus['genus']
          .toString()
          .replaceAll('Pokémon', '')
          .replaceAll('Pokemon', '')
          .trim();

      String translated =
          await TranslationService.translateCategory(englishCategory);
      translated = TranslationService.fixPortugueseSpelling(translated);
      return 'Pokémon $translated';
    }

    // 3. Fallback para espanhol usando múltiplas APIs
    genus = genera.firstWhere(
      (g) => g['language']['name'] == 'es',
      orElse: () => null,
    );

    if (genus != null) {
      String spanishCategory = genus['genus']
          .toString()
          .replaceAll('Pokémon', '')
          .replaceAll('Pokemon', '')
          .trim();

      String translated = await _translateSpanishToPortuguese(spanishCategory);
      if (translated == spanishCategory) {
        translated = await TranslationService.translateWithMultipleAPIs(
          spanishCategory,
          sourceLang: 'es',
        );
      }
      translated = TranslationService.fixPortugueseSpelling(translated);
      return 'Pokémon $translated';
    }

    return 'Pokémon';
  }

  // Função específica para traduzir do espanhol para português
  static Future<String> _translateSpanishToPortuguese(
      String spanishText) async {
    // Mapeamento direto para palavras comuns em espanhol
    final Map<String, String> spanishToPortuguese = {
      'Cerdo': 'Porco',
      'Cerdo Fuego': 'Porco Fogo',
      'Cerdo Fogo': 'Porco Fogo',
      'Rayo': 'Raio',
      'Rayo Pokémon': 'Raio Pokémon',
      'Pokémon Rayo': 'Pokémon Raio',
      'Fuego': 'Fogo',
      'Agua': 'Água',
      'Planta': 'Planta',
      'Veneno': 'Veneno',
      'Eléctrico': 'Elétrico',
      'Tierra': 'Terra',
      'Aire': 'Ar',
      'Hielo': 'Gelo',
      'Dragón': 'Dragão',
      'Siniestro': 'Sombrio',
      'Acero': 'Metálico',
      'Hada': 'Fada',
      'Lucha': 'Lutador',
      'Roca': 'Pedra',
      'Fantasma': 'Fantasma',
      'Bicho': 'Inseto',
      'Psíquico': 'Psíquico',
      'Normal': 'Normal',
      'Pokémon': 'Pokémon',
      'Pokemon': 'Pokémon',
      'Electrizado': 'Eletrizado',
      'Flama': 'Chama',
      'Semilla': 'Semente',
      'Lagarto': 'Lagarto',
      'Tortuga': 'Tartaruga',
      'Marisco': 'Marisco',
      'Gusano': 'Verme',
      'Capullo': 'Casulo',
      'Mariposa': 'Borboleta',
      'Ave': 'Pássaro',
      'Ratón': 'Rato',
      'Serpiente': 'Cobra',
      'Zorro': 'Raposa',
      'Globo': 'Balão',
      'Murciélago': 'Morcego',
      'Seta': 'Cogumelo',
    };

    // Verifica se tem tradução direta (exata)
    if (spanishToPortuguese.containsKey(spanishText)) {
      return spanishToPortuguese[spanishText]!;
    }

    // Verifica se contém alguma palavra conhecida
    String translated = spanishText;
    for (var entry in spanishToPortuguese.entries) {
      if (translated.contains(entry.key)) {
        translated = translated.replaceAll(entry.key, entry.value);
      }
    }

    // Se mudou alguma coisa, retorna
    if (translated != spanishText) {
      return translated;
    }

    // Se não encontrar, tenta tradução automática
    try {
      final response = await http
          .post(
            Uri.parse('https://libretranslate.com/translate'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'q': spanishText,
              'source': 'es',
              'target': 'pt',
              'format': 'text',
            }),
          )
          .timeout(ApiConstants.apiTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['translatedText'];
      }
    } catch (e) {
      debugPrint('Erro na tradução do espanhol: $e');
    }

    return spanishText;
  }

  static Future<String> _getDescription(
      Map<String, dynamic> speciesData) async {
    final flavorTexts = speciesData['flavor_text_entries'] as List;

    // Tenta português do Brasil
    var entry = flavorTexts.firstWhere(
      (e) => e['language']['name'] == 'pt-BR',
      orElse: () => null,
    );

    if (entry == null) {
      // Tenta português de Portugal
      entry = flavorTexts.firstWhere(
        (e) => e['language']['name'] == 'pt',
        orElse: () => null,
      );
    }

    if (entry != null) {
      return entry['flavor_text']
          .toString()
          .replaceAll('\n', ' ')
          .replaceAll('\f', ' ');
    }

    // Fallback para inglês traduzido - CORRIGIDO
    final englishEntry = flavorTexts.firstWhere(
      (e) => e['language']['name'] == 'en',
      orElse: () => null,
    );

    if (englishEntry != null) {
      String englishText = englishEntry['flavor_text']
          .toString()
          .replaceAll('\n', ' ')
          .replaceAll('\f', ' ');

      String translated =
          await TranslationService.translateWithMultipleAPIs(englishText);
      return TranslationService.fixPortugueseSpelling(translated);
    }

    return 'Descrição não disponível para este Pokémon.';
  }
}
