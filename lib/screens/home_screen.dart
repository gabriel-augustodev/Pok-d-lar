import 'dart:async';
import 'package:flutter/material.dart';
import '../models/exchange_rate_model.dart';
import '../models/pokemon_model.dart';
import '../services/exchange_service.dart';
import '../services/home_widget_service.dart';
import '../services/pokemon_service.dart';
import '../services/storage_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/control_buttons.dart';
import '../widgets/custom_error_widget.dart';
import '../widgets/exchange_card.dart';
import '../widgets/lights_decorative.dart';
import '../widgets/loading_widget.dart';
import '../widgets/pokedex_app_bar.dart';
import '../widgets/pokedex_card.dart';

class HomeScreen extends StatefulWidget {
  final void Function(bool currentlyDark)? onToggleTheme;

  const HomeScreen({super.key, this.onToggleTheme});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ExchangeRateModel _exchangeRate = ExchangeRateModel.empty();
  PokemonModel _pokemon = PokemonModel.empty();
  final List<({ExchangeRateModel rate, PokemonModel pokemon})> _history = [];
  List<PokemonModel> _favorites = [];
  bool _isLoading = true;
  bool _isTranslating = false;
  bool _isSimulating = false;
  String? _errorMessage;

  Timer? _autoCheckTimer;
  bool _isFirstLoad = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    _loadData();
    _startAutoCheck();
  }

  @override
  void dispose() {
    _stopAutoCheck();
    TTSService.stop();
    super.dispose();
  }

  Future<void> _loadFavorites() async {
    final loaded = await StorageService.loadFavorites();
    if (!mounted) return;
    setState(() {
      _favorites = loaded;
    });
  }

  void _startAutoCheck() {
    _autoCheckTimer =
        Timer.periodic(const Duration(seconds: 10), (timer) async {
      if (!_isLoading && !_isFirstLoad && !_isSimulating) {
        await _checkForChanges();
      }
    });
  }

  void _stopAutoCheck() {
    _autoCheckTimer?.cancel();
    _autoCheckTimer = null;
  }

  Future<void> _checkForChanges() async {
    try {
      final newRate = await ExchangeService.fetchDollarRateIfChanged();

      if (newRate != null) {
        debugPrint(
            '💰 Valor mudou! Antigo: ${ExchangeService.getLastValue()} -> Novo: ${newRate.value}');

        final oldPokemonNumber = _pokemon.number;

        setState(() {
          _isTranslating = true;
        });

        final newPokemon = await PokemonService.getPokemonByRate(newRate.value);

        if (!mounted) return;
        setState(() {
          if (_pokemon.number > 0) {
            _history.add((rate: _exchangeRate, pokemon: _pokemon));
          }
          _exchangeRate = newRate;
          _pokemon = newPokemon;
          _isTranslating = false;
        });

        unawaited(StorageService.saveLastState(newRate.value, newPokemon));
        unawaited(
          HomeWidgetService.updateWidget(
            pokemon: newPokemon,
            rate: newRate,
          ),
        );

        if (mounted && oldPokemonNumber != newPokemon.number) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.trending_up, size: 16, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Cotação mudou: ${newRate.formattedValue} → Pokémon #${newPokemon.number}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              duration: const Duration(seconds: 3),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Erro ao verificar mudanças: $e');
    }
  }

  Future<void> _loadData({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _isSimulating = false;
      });
    }

    setState(() {
      _isTranslating = true;
    });

    try {
      final newRate = await ExchangeService.fetchDollarRateModel();
      final pokemon = await PokemonService.getPokemonByRate(newRate.value);

      if (!mounted) return;
      setState(() {
        if (!_isFirstLoad &&
            _pokemon.number > 0 &&
            _pokemon.number != pokemon.number) {
          _history.add((rate: _exchangeRate, pokemon: _pokemon));
        }
        _exchangeRate = newRate;
        _pokemon = pokemon;
        _isFirstLoad = false;
      });

      unawaited(StorageService.saveLastState(newRate.value, pokemon));
      unawaited(
        HomeWidgetService.updateWidget(
          pokemon: pokemon,
          rate: newRate,
        ),
      );
    } catch (e) {
      // Fallback offline: exibe o último Pokémon salvo localmente se disponível
      final cachedState = await StorageService.loadLastState();
      if (!mounted) return;
      if (cachedState != null && _pokemon.number == 0) {
        setState(() {
          _exchangeRate = ExchangeRateModel(
            value: cachedState.rate,
            fromCurrency: 'USD',
            toCurrency: 'BRL',
          );
          _pokemon = cachedState.pokemon;
          _isFirstLoad = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sem conexão. Exibindo último Pokémon salvo.'),
            duration: Duration(seconds: 3),
          ),
        );
      } else if (_pokemon.number == 0) {
        setState(() {
          _errorMessage = 'Erro ao carregar dados. Verifique sua conexão.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isTranslating = false;
        });
      }
    }
  }

  void _goBackInHistory() {
    if (_history.isEmpty) return;
    final previous = _history.removeLast();
    setState(() {
      _exchangeRate = previous.rate;
      _pokemon = previous.pokemon;
    });
  }

  bool get _isCurrentFavorite =>
      _favorites.any((p) => p.number == _pokemon.number);

  Future<void> _toggleFavorite() async {
    if (_pokemon.number <= 0) return;
    final wasFavorite = _isCurrentFavorite;
    setState(() {
      if (wasFavorite) {
        _favorites.removeWhere((p) => p.number == _pokemon.number);
      } else {
        _favorites.add(_pokemon);
      }
    });
    await StorageService.saveFavorites(_favorites);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasFavorite
              ? '${_pokemon.name} removido dos favoritos.'
              : '${_pokemon.name} adicionado aos favoritos!',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _simulateInput(double simulatedRate) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _isTranslating = true;
      _isSimulating = true;
    });

    try {
      final pokemon = await PokemonService.getPokemonByRate(simulatedRate);
      if (!mounted) return;
      setState(() {
        if (_pokemon.number > 0 && _pokemon.number != pokemon.number) {
          _history.add((rate: _exchangeRate, pokemon: _pokemon));
        }
        _exchangeRate = ExchangeRateModel(
          value: simulatedRate,
          fromCurrency: 'USD',
          toCurrency: 'BRL',
        );
        _pokemon = pokemon;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível buscar o Pokémon simulado.'),
          duration: Duration(seconds: 2),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isTranslating = false;
        });
      }
    }
  }

  void _showSearchDialog() {
    final controller = TextEditingController();
    bool byPokedexNumber = false;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Simular / Buscar'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      ChoiceChip(
                        label: const Text('Cotação (R\$)'),
                        selected: !byPokedexNumber,
                        onSelected: (_) =>
                            setDialogState(() => byPokedexNumber = false),
                      ),
                      ChoiceChip(
                        label: const Text('Nº Pokédex'),
                        selected: byPokedexNumber,
                        onSelected: (_) =>
                            setDialogState(() => byPokedexNumber = true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: !byPokedexNumber,
                    ),
                    decoration: InputDecoration(
                      labelText: byPokedexNumber
                          ? 'Número (1 a 1025)'
                          : 'Valor em reais (ex: 1.50)',
                      border: const OutlineInputBorder(),
                    ),
                    autofocus: true,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final raw = controller.text.trim().replaceAll(',', '.');
                    final parsed = double.tryParse(raw);
                    if (parsed == null || parsed <= 0) {
                      return;
                    }
                    Navigator.pop(dialogContext);
                    final simulatedRate =
                        byPokedexNumber ? parsed / 100.0 : parsed;
                    _simulateInput(simulatedRate);
                  },
                  child: const Text('Buscar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showFavoritesSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'POKÉMON FAVORITOS',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_favorites.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text('Nenhum Pokémon favoritado ainda.'),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _favorites.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final fav = _favorites[index];
                          return ListTile(
                            leading: fav.imageUrl.isNotEmpty
                                ? Image.network(fav.imageUrl, width: 40)
                                : const Icon(Icons.catching_pokemon),
                            title: Text(
                              '${Helpers.formatPokemonNumber(fav.number)} ${fav.name}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(fav.type),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.red),
                              onPressed: () async {
                                setState(() {
                                  _favorites.removeWhere(
                                      (p) => p.number == fav.number);
                                });
                                setModalState(() {});
                                await StorageService.saveFavorites(_favorites);
                              },
                            ),
                            onTap: () {
                              Navigator.pop(context);
                              setState(() {
                                if (_pokemon.number > 0 &&
                                    _pokemon.number != fav.number) {
                                  _history.add(
                                    (rate: _exchangeRate, pokemon: _pokemon),
                                  );
                                }
                                _pokemon = fav;
                              });
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.pokedexDarkRed : AppTheme.pokedexRed,
      body: SafeArea(
        child: Column(
          children: [
            PokedexAppBar(
              onSearch: _showSearchDialog,
              favoritesCount: _favorites.length,
              onShowFavorites: _showFavoritesSheet,
              onToggleTheme: widget.onToggleTheme,
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkBackground : Colors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: isDark
                            ? [AppTheme.darkBackground, const Color(0xFF121317)]
                            : [Colors.grey[100]!, Colors.white],
                      ),
                    ),
                    child: Column(
                      children: [
                        const LightsDecorative(),
                        Expanded(
                          child: _isLoading && _isFirstLoad
                              ? const LoadingWidget()
                              : _errorMessage != null
                                  ? CustomErrorWidget(
                                      message: _errorMessage!,
                                      onRetry: () => _loadData(),
                                    )
                                  : _buildContent(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _loadData(),
        backgroundColor: AppTheme.pokedexLightBlue,
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          if (_isSimulating)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ActionChip(
                avatar: const Icon(Icons.close, size: 16),
                label: const Text('Modo simulação • Voltar à cotação real'),
                onPressed: () => _loadData(),
              ),
            ),
          PokemonCard(
            pokemon: _pokemon,
            isLoadingPokemon: _isLoading,
            pokemonNumber: _pokemon.number,
          ),
          const SizedBox(height: 20),
          ExchangeCard(
            dolarValue: _exchangeRate.value,
            pctChange: _exchangeRate.pctChange,
            pokemonDescription: _pokemon.description,
            pokemonCategory: _pokemon.category,
            isTranslating: _isTranslating,
          ),
          const SizedBox(height: 20),
          ControlButtons(
            pokemon: _pokemon,
            dollarValue: _exchangeRate.value,
            canGoBack: _history.isNotEmpty,
            isFavorite: _isCurrentFavorite,
            onBack: _goBackInHistory,
            onToggleFavorite: _toggleFavorite,
          ),
        ],
      ),
    );
  }
}
