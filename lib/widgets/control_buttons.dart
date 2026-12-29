import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../models/pokemon_model.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';

class ControlButtons extends StatelessWidget {
  final PokemonModel pokemon;
  final double dollarValue;
  final bool canGoBack;
  final bool isFavorite;
  final VoidCallback? onBack;
  final VoidCallback? onToggleFavorite;

  const ControlButtons({
    super.key,
    required this.pokemon,
    this.dollarValue = 0.0,
    this.canGoBack = false,
    this.isFavorite = false,
    this.onBack,
    this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildButton(
          context,
          Icons.arrow_back,
          canGoBack ? AppTheme.pokedexYellow : AppTheme.pokedexGray,
          tooltip: 'Voltar no histórico',
          onPressed: () {
            if (canGoBack && onBack != null) {
              onBack!();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Nenhum Pokémon anterior no histórico.'),
                  duration: Duration(seconds: 1),
                ),
              );
            }
          },
        ),
        const SizedBox(width: 16),
        _buildButton(
          context,
          Icons.volume_up,
          AppTheme.pokedexLightBlue,
          tooltip: 'Ouvir Pokédex',
          onPressed: () async {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Row(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 10),
                    Text('Pokédex falando...'),
                  ],
                ),
                duration: Duration(seconds: 5),
              ),
            );

            await TTSService.speakPokemonInfo(
              name: pokemon.name,
              type: pokemon.type,
              category: pokemon.category,
              description: pokemon.description,
              context: context,
            );
          },
        ),
        const SizedBox(width: 16),
        _buildButton(
          context,
          isFavorite ? Icons.favorite : Icons.favorite_border,
          AppTheme.pokedexRed,
          tooltip: 'Favoritar',
          onPressed: () {
            if (onToggleFavorite != null) {
              onToggleFavorite!();
            }
          },
        ),
        const SizedBox(width: 16),
        _buildButton(
          context,
          Icons.share,
          Colors.green,
          tooltip: 'Compartilhar',
          onPressed: () {
            if (pokemon.number <= 0) return;
            final rateText = Helpers.formatCurrency(dollarValue);
            final numberText = Helpers.formatPokemonNumber(pokemon.number);
            Share.share(
              'O dólar hoje está $rateText e virou ${pokemon.name} ($numberText) no PokeDólar! 💰⚡',
            );
          },
        ),
      ],
    );
  }

  Widget _buildButton(
    BuildContext context,
    IconData icon,
    Color color, {
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(
            color: AppTheme.black26,
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon, color: Colors.white, size: 20),
        onPressed: onPressed,
      ),
    );
  }
}
