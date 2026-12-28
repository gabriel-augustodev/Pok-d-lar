import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../models/exchange_rate_model.dart';
import '../models/pokemon_model.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class HomeWidgetService {
  static const MethodChannel _channel =
      MethodChannel('com.example.pokedolar/widget');

  static Future<void> updateWidget({
    required PokemonModel pokemon,
    required ExchangeRateModel rate,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    Uint8List? imageBytes;
    if (pokemon.imageUrl.isNotEmpty) {
      try {
        final response = await http
            .get(Uri.parse(pokemon.imageUrl))
            .timeout(ApiConstants.apiTimeout);
        if (response.statusCode == 200) {
          imageBytes = response.bodyBytes;
        }
      } catch (e) {
        debugPrint('Erro ao baixar imagem para o widget: $e');
      }
    }

    try {
      await _channel.invokeMethod('updateWidget', {
        'pokemonName': pokemon.name,
        'pokemonNumber': Helpers.formatPokemonNumber(pokemon.number),
        'dollarValue': rate.formattedValue,
        'imageBytes': imageBytes,
      });
    } catch (e) {
      debugPrint('Erro ao atualizar widget da tela inicial: $e');
    }
  }
}
