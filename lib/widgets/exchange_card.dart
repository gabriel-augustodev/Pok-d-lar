import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';

class ExchangeCard extends StatelessWidget {
  final double dolarValue;
  final double? pctChange;
  final String pokemonDescription;
  final String pokemonCategory;
  final bool isTranslating;

  const ExchangeCard({
    super.key,
    required this.dolarValue,
    this.pctChange,
    required this.pokemonDescription,
    required this.pokemonCategory,
    required this.isTranslating,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasPct = pctChange != null;
    final isPositive = (pctChange ?? 0) >= 0;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(
            color: AppTheme.black26,
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header azul com cotação e variação do dia
          Container(
            padding: const EdgeInsets.all(15),
            decoration: const BoxDecoration(
              color: AppTheme.pokedexLightBlue,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'COTAÇÃO DO DÓLAR',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    if (hasPct) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isPositive
                              ? Colors.green.shade600
                              : Colors.red.shade600,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${isPositive ? '▲ +' : '▼ '}${pctChange!.toStringAsFixed(2)}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      Helpers.formatCurrency(dolarValue),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Categoria do Pokémon
          if (pokemonCategory.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 15, 15, 5),
              child: Text(
                pokemonCategory.toUpperCase(),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color:
                      isDark ? AppTheme.pokedexYellow : AppTheme.pokedexDarkRed,
                  letterSpacing: 1,
                ),
              ),
            ),
          // Descrição do Pokémon
          if (pokemonDescription.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 5, 15, 15),
              child: isTranslating
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                                AppTheme.pokedexLightBlue),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Traduzindo...',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.pokedexGray,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      pokemonDescription,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.grey[300] : AppTheme.grey700,
                        fontStyle: FontStyle.italic,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
            ),
        ],
      ),
    );
  }
}
