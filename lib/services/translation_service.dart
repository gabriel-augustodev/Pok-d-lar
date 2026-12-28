import 'dart:convert';
import 'package:http/http.dart' as http;

class TranslationService {
  // Função para corrigir ortografia em português
  static String fixPortugueseSpelling(String text) {
    return text
        .replaceAll('Electrizado', 'Eletrizado')
        .replaceAll('ELECTRIZADO', 'ELETRIZADO')
        .replaceAll('electrizado', 'eletrizado')
        .replaceAll('Electrizada', 'Eletrizada')
        .replaceAll('ELECTRIZADA', 'ELETRIZADA')
        .replaceAll('electrizada', 'eletrizada')
        .replaceAll('Rayo', 'Raio')
        .replaceAll('RAYO', 'RAIO')
        .replaceAll('rayo', 'raio')
        .replaceAll('Cerdo', 'Porco')
        .replaceAll('CERDO', 'PORCO')
        .replaceAll('cerdo', 'porco')
        .replaceAll('Fuego', 'Fogo')
        .replaceAll('FUEGO', 'FOGO')
        .replaceAll('fuego', 'fogo')
        .replaceAll('Cerdo Fuego', 'Porco Fogo')
        .replaceAll('Cerdo Fogo', 'Porco Fogo')
        .replaceAll('Electrico', 'Elétrico')
        .replaceAll('ELECTRICO', 'ELÉTRICO')
        .replaceAll('electrico', 'elétrico')
        .replaceAll('eletrico', 'elétrico')
        .replaceAll('Eletrico', 'Elétrico')
        .replaceAll('ELETRICO', 'ELÉTRICO')
        .replaceAll('Flama', 'Chama')
        .replaceAll('flama', 'chama')
        .replaceAll('Tierra', 'Terra')
        .replaceAll('tierra', 'terra')
        .replaceAll('Agua', 'Água')
        .replaceAll('agua', 'água');
  }

  // Mapeamento de categorias comuns para tradução rápida
  static const Map<String, String> _commonCategories = {
    'Seed': 'Semente',
    'Lizard': 'Lagarto',
    'Flame': 'Chama',
    'Tiny Turtle': 'Tartaruguinha',
    'Turtle': 'Tartaruga',
    'Prototurtle': 'Tartaruga Primitiva',
    'Shellfish': 'Marisco',
    'Worm': 'Verme',
    'Cocoon': 'Casulo',
    'Butterfly': 'Borboleta',
    'Hairy Bug': 'Inseto Peludo',
    'Poison Bee': 'Abelha Venenosa',
    'Tiny Bird': 'Passarinho',
    'Bird': 'Pássaro',
    'Electric': 'Elétrico',
    'Electrified': 'Eletrizado',
    'Mouse': 'Rato',
    'Beak': 'Bico',
    'Snake': 'Cobra',
    'Cobra': 'Naja',
    'Poison Pin': 'Espinho Venenoso',
    'Drill': 'Broca',
    'Fairy': 'Fada',
    'Fox': 'Raposa',
    'Balloon': 'Balão',
    'Bat': 'Morcego',
    'Mushroom': 'Cogumelo',
    'Bug Catcher': 'Coletor de Insetos',
    'Tadpole': 'Girino',
    'Armor': 'Armadura',
    'Spikes': 'Espinhos',
    'Magnet': 'Ímã',
    'Kissing': 'Beijo',
    'Mime': 'Mímico',
    'Shape-Shifter': 'Transformista',
    'Barrier': 'Barreira',
    'Megaton': 'Megatonelada',
    'Mythical': 'Mítico',
    'Legendary': 'Lendário',
    'Thunderbolt': 'Raio',
    'Lightning': 'Relâmpago',
    'Bolt': 'Raio',
  };

  // Traduz categorias usando mapeamento local antes de recorrer às APIs
  static Future<String> translateCategory(String englishCategory) async {
    final trimmed = englishCategory.trim();
    if (_commonCategories.containsKey(trimmed)) {
      return _commonCategories[trimmed]!;
    }
    return translateWithMultipleAPIs(trimmed);
  }

  // Método principal de tradução com fallback entre múltiplas APIs
  static Future<String> translateWithMultipleAPIs(
    String text, {
    String sourceLang = 'en',
  }) async {
    final List<Future<String?>> translationAttempts = [
      _translateWithMyMemory(text, sourceLang: sourceLang),
      _translateWithLingva(text, sourceLang: sourceLang),
      _translateWithLibreTranslate(text, sourceLang: sourceLang),
    ];

    for (var attempt in translationAttempts) {
      try {
        final result = await attempt.timeout(const Duration(seconds: 5));
        if (result != null &&
            result.isNotEmpty &&
            result.toLowerCase() != text.toLowerCase()) {
          return result;
        }
      } catch (e) {
        continue;
      }
    }
    return text;
  }

  static Future<String?> _translateWithLibreTranslate(
    String text, {
    String sourceLang = 'en',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('https://libretranslate.com/translate'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'q': text,
          'source': sourceLang,
          'target': 'pt',
          'format': 'text',
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['translatedText'];
      }
    } catch (e) {}
    return null;
  }

  static Future<String?> _translateWithMyMemory(
    String text, {
    String sourceLang = 'en',
  }) async {
    try {
      final response = await http.get(Uri.parse(
          'https://api.mymemory.translated.net/get?q=${Uri.encodeComponent(text)}&langpair=$sourceLang|pt'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['responseData'] != null &&
            data['responseData']['translatedText'] != null) {
          return data['responseData']['translatedText'];
        }
      }
    } catch (e) {}
    return null;
  }

  static Future<String?> _translateWithLingva(
    String text, {
    String sourceLang = 'en',
  }) async {
    try {
      final response = await http.get(Uri.parse(
          'https://lingva.ml/api/v1/$sourceLang/pt/${Uri.encodeComponent(text)}'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['translation'];
      }
    } catch (e) {}
    return null;
  }
}
