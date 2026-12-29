import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PokedexAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onSearch;
  final VoidCallback? onShowFavorites;
  final int favoritesCount;
  final void Function(bool currentlyDark)? onToggleTheme;

  const PokedexAppBar({
    super.key,
    this.onSearch,
    this.onShowFavorites,
    this.favoritesCount = 0,
    this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          _buildMainLight(),
          const SizedBox(width: 6),
          _buildSmallLight(Colors.yellow),
          _buildSmallLight(Colors.green),
          _buildSmallLight(Colors.red),
          const Spacer(),
          if (onSearch != null)
            _buildActionIcon(
              tooltip: 'Simular / Buscar',
              onPressed: onSearch!,
              icon: const Icon(Icons.search, color: Colors.white, size: 20),
            ),
          if (onShowFavorites != null)
            _buildActionIcon(
              tooltip: 'Favoritos ($favoritesCount)',
              onPressed: onShowFavorites!,
              icon: Badge(
                isLabelVisible: favoritesCount > 0,
                label: Text('$favoritesCount'),
                child: const Icon(Icons.bookmarks_outlined,
                    color: Colors.white, size: 19),
              ),
            ),
          if (onToggleTheme != null)
            _buildActionIcon(
              tooltip: isDark ? 'Modo claro' : 'Modo escuro',
              onPressed: () => onToggleTheme!(isDark),
              icon: Icon(
                isDark ? Icons.light_mode : Icons.dark_mode,
                color: Colors.white,
                size: 19,
              ),
            ),
          const SizedBox(width: 4),
          const Text(
            'POKÉDEX',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionIcon({
    required String tooltip,
    required VoidCallback onPressed,
    required Widget icon,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      icon: icon,
    );
  }

  Widget _buildMainLight() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.pokedexLightBlue,
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: AppTheme.black26,
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 16,
          height: 16,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildSmallLight(Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2.5),
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(color: Colors.white, width: 1),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(86);
}
