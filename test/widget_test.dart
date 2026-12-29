import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedolar/main.dart';
import 'package:pokedolar/models/exchange_rate_model.dart';
import 'package:pokedolar/models/pokemon_model.dart';
import 'package:pokedolar/services/translation_service.dart';
import 'package:pokedolar/utils/helpers.dart';

void main() {
  test('Helpers formata número da Pokédex e moeda corretamente', () {
    expect(Helpers.formatPokemonNumber(25), 'Nº 0025');
    expect(Helpers.formatPokemonNumber(525), 'Nº 0525');
    expect(Helpers.formatCurrency(5.25), 'R\$ 5.25');
  });

  test('ExchangeRateModel calcula número do Pokémon e formata valor', () {
    const rate = ExchangeRateModel(
      value: 5.18,
      fromCurrency: 'USD',
      toCurrency: 'BRL',
    );
    expect(rate.pokemonNumber, 518);
    expect(rate.formattedValue, 'R\$ 5.18');
  });

  test('PokemonModel serializa e desserializa JSON corretamente', () {
    const model = PokemonModel(
      number: 25,
      name: 'Pikachu',
      imageUrl: 'https://example.com/pikachu.png',
      shinyImageUrl: 'https://example.com/pikachu_shiny.png',
      type: 'Elétrico',
      category: 'Pokémon Rato',
      description: 'Armazena eletricidade nas bochechas.',
      heightMeters: 0.4,
      weightKg: 6.0,
      stats: {'HP': 35, 'Ataque': 55},
    );

    final restored = PokemonModel.fromJson(model.toJson());
    expect(restored.number, 25);
    expect(restored.name, 'Pikachu');
    expect(restored.shinyImageUrl, 'https://example.com/pikachu_shiny.png');
    expect(restored.heightMeters, 0.4);
    expect(restored.weightKg, 6.0);
    expect(restored.stats['HP'], 35);
  });

  test('TranslationService corrige termos comuns em português', () {
    expect(
      TranslationService.fixPortugueseSpelling('Cerdo Fuego'),
      'Porco Fogo',
    );
    expect(
      TranslationService.fixPortugueseSpelling('Electrizado'),
      'Eletrizado',
    );
  });

  testWidgets('MyApp renderiza a tela inicial da Pokédex',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byIcon(Icons.refresh), findsOneWidget);
  });
}
