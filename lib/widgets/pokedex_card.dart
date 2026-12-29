import 'package:flutter/material.dart';
import '../models/pokemon_model.dart';
import '../services/pokemon_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';

class PokemonCard extends StatefulWidget {
  final PokemonModel pokemon;
  final bool isLoadingPokemon;
  final int pokemonNumber;

  const PokemonCard({
    super.key,
    required this.pokemon,
    required this.isLoadingPokemon,
    required this.pokemonNumber,
  });

  @override
  State<PokemonCard> createState() => _PokemonCardState();
}

class _PokemonCardState extends State<PokemonCard> {
  bool _showShiny = false;
  bool _showDetails = false;

  @override
  void didUpdateWidget(covariant PokemonCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pokemonNumber != widget.pokemonNumber) {
      _showShiny = false;
    }
  }

  Color _getTypeColor(String type) {
    final Map<String, String> reverseTranslation = {};
    PokemonService.typeTranslations.forEach((key, value) {
      reverseTranslation[value.toLowerCase()] = key;
    });

    String mainType = type.split(' / ')[0].toLowerCase();
    String englishType = reverseTranslation[mainType] ?? mainType;

    switch (englishType) {
      case 'normal':
        return Colors.grey[400]!;
      case 'fire':
        return Colors.orange;
      case 'water':
        return Colors.blue;
      case 'electric':
        return Colors.yellow[700]!;
      case 'grass':
        return Colors.green;
      case 'ice':
        return Colors.lightBlue;
      case 'fighting':
        return Colors.brown;
      case 'poison':
        return Colors.purple;
      case 'ground':
        return Colors.brown[300]!;
      case 'flying':
        return Colors.indigo[200]!;
      case 'psychic':
        return Colors.pink;
      case 'bug':
        return Colors.lightGreen;
      case 'rock':
        return Colors.grey[600]!;
      case 'ghost':
        return Colors.deepPurple;
      case 'dragon':
        return Colors.indigo;
      case 'dark':
        return Colors.grey[850]!;
      case 'steel':
        return Colors.blueGrey;
      case 'fairy':
        return Colors.pink[100]!;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pokemon = widget.pokemon;
    final activeImageUrl = (_showShiny && pokemon.shinyImageUrl.isNotEmpty)
        ? pokemon.shinyImageUrl
        : pokemon.imageUrl;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(
            color: AppTheme.black26,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
        border: Border.all(color: AppTheme.pokedexGray, width: 2),
      ),
      child: Column(
        children: [
          // Header cinza com número e toggle Shiny
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            decoration: const BoxDecoration(
              color: AppTheme.pokedexGray,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 32),
                Text(
                  Helpers.formatPokemonNumber(widget.pokemonNumber),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                if (pokemon.shinyImageUrl.isNotEmpty)
                  GestureDetector(
                    onTap: () => setState(() => _showShiny = !_showShiny),
                    child: Icon(
                      Icons.auto_awesome,
                      size: 20,
                      color: _showShiny ? AppTheme.pokedexYellow : Colors.white70,
                    ),
                  )
                else
                  const SizedBox(width: 20),
              ],
            ),
          ),
          // Imagem do Pokémon
          Container(
            padding: const EdgeInsets.all(20),
            child: widget.isLoadingPokemon
                ? const SizedBox(
                    height: 150,
                    child: Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                            AppTheme.pokedexLightBlue),
                      ),
                    ),
                  )
                : activeImageUrl.isEmpty
                    ? const SizedBox(
                        height: 150,
                        child: Icon(Icons.catching_pokemon,
                            size: 80, color: AppTheme.pokedexGray),
                      )
                    : Image.network(
                        activeImageUrl,
                        height: 150,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.network(
                            'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/${widget.pokemonNumber}.png',
                            height: 150,
                          );
                        },
                      ),
          ),
          // Nome do Pokémon
          Text(
            pokemon.name.isNotEmpty ? pokemon.name : '???',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppTheme.pokedexDarkRed,
            ),
          ),
          // Tipo e botão de detalhes
          if (pokemon.type.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                    decoration: BoxDecoration(
                      color: _getTypeColor(pokemon.type),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      pokemon.type,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (pokemon.stats.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => setState(() => _showDetails = !_showDetails),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppTheme.pokedexLightBlue),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _showDetails ? 'Ocultar' : 'Detalhes',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.pokedexLightBlue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Icon(
                              _showDetails
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              size: 16,
                              color: AppTheme.pokedexLightBlue,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          // Detalhes extras: altura, peso e stats base
          if (_showDetails && pokemon.stats.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: Column(
                children: [
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text(
                        'Altura: ${pokemon.heightMeters.toStringAsFixed(1)} m',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.grey[300] : AppTheme.grey700,
                        ),
                      ),
                      Text(
                        'Peso: ${pokemon.weightKg.toStringAsFixed(1)} kg',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.grey[300] : AppTheme.grey700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...pokemon.stats.entries.map((entry) {
                    final progress = (entry.value / 180).clamp(0.0, 1.0);
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 72,
                            child: Text(
                              entry.key,
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? Colors.grey[300]
                                    : AppTheme.grey700,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 30,
                            child: Text(
                              '${entry.value}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 6,
                                backgroundColor: Colors.grey.withOpacity(0.2),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppTheme.pokedexLightBlue,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
