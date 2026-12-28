import 'dart:async';
import 'package:flutter/material.dart';
import '../models/exchange_rate_model.dart';
import '../models/pokemon_model.dart';
import '../services/exchange_service.dart';
import '../services/pokemon_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../widgets/pokedex_app_bar.dart';
import '../widgets/lights_decorative.dart';
import '../widgets/pokedex_card.dart';
import '../widgets/exchange_card.dart';
import '../widgets/control_buttons.dart';
import '../widgets/loading_widget.dart';
import '../widgets/custom_error_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ExchangeRateModel _exchangeRate = ExchangeRateModel.empty();
  PokemonModel _pokemon = PokemonModel.empty();
  final List<({ExchangeRateModel rate, PokemonModel pokemon})> _history = [];
  final Set<int> _favoriteNumbers = {};
  bool _isLoading = true;
  bool _isTranslating = false;
  String? _errorMessage;
  DateTime _lastUpdate = DateTime.now();
  String _lastChangeInfo = 'Aguardando primeira atualização...';

  Timer? _autoCheckTimer;
  bool _isFirstLoad = true;

  @override
  void initState() {
    super.initState();
    _loadData();
    _startAutoCheck();
  }

  @override
  void dispose() {
    _stopAutoCheck();
    TTSService.stop();
    super.dispose();
  }

  // Verificar a cada 10 segundos se houve mudança
  void _startAutoCheck() {
    _autoCheckTimer =
        Timer.periodic(const Duration(seconds: 10), (timer) async {
      if (!_isLoading && !_isFirstLoad) {
        await _checkForChanges();
      }
    });
  }

  void _stopAutoCheck() {
    _autoCheckTimer?.cancel();
    _autoCheckTimer = null;
  }

  // Verifica se o valor mudou e só atualiza se necessário
  Future<void> _checkForChanges() async {
    try {
      final newValue = await ExchangeService.fetchDollarRateIfChanged();

      if (newValue != null) {
        // Houve mudança! Atualizar tudo
        debugPrint(
            '💰 Valor mudou! Antigo: ${ExchangeService.getLastValue()} -> Novo: $newValue');

        final oldPokemonNumber = _pokemon.number;

        setState(() {
          _isTranslating = true;
        });

        // Buscar novo Pokémon
        final newPokemon = await PokemonService.getPokemonByRate(newValue);
        final newRate = ExchangeRateModel(
          value: newValue,
          fromCurrency: 'USD',
          toCurrency: 'BRL',
        );

        if (!mounted) return;
        setState(() {
          if (_pokemon.number > 0) {
            _history.add((rate: _exchangeRate, pokemon: _pokemon));
          }
          _exchangeRate = newRate;
          _pokemon = newPokemon;
          _lastUpdate = DateTime.now();
          _isTranslating = false;

          // Gerar mensagem de mudança
          if (oldPokemonNumber != newPokemon.number) {
            _lastChangeInfo =
                '✨ Mudou de #$oldPokemonNumber para #${newPokemon.number}!';
          } else {
            _lastChangeInfo = '📈 Valor mudou, mas Pokémon permaneceu o mesmo';
          }
        });

        // Mostrar notificação
        if (mounted) {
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
      } else {
        // Sem mudança, apenas atualiza o horário da última verificação
        if (mounted) {
          setState(() {
            _lastUpdate = DateTime.now();
          });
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
      });
    }

    setState(() {
      _isTranslating = true;
    });

    try {
      final rateValue = await ExchangeService.fetchDollarRate();
      final pokemon = await PokemonService.getPokemonByRate(rateValue);
      final newRate = ExchangeRateModel(
        value: rateValue,
        fromCurrency: 'USD',
        toCurrency: 'BRL',
      );

      if (!mounted) return;
      setState(() {
        if (!_isFirstLoad && _pokemon.number > 0 && _pokemon.number != pokemon.number) {
          _history.add((rate: _exchangeRate, pokemon: _pokemon));
        }
        _exchangeRate = newRate;
        _pokemon = pokemon;
        _lastUpdate = DateTime.now();
        _lastChangeInfo = '✅ Dados carregados com sucesso!';
        _isFirstLoad = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Erro ao carregar dados. Verifique sua conexão.';
      });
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
      _lastChangeInfo = '↩️ Exibindo #${previous.pokemon.number} do histórico';
    });
  }

  void _toggleFavorite() {
    if (_pokemon.number <= 0) return;
    final wasFavorite = _favoriteNumbers.contains(_pokemon.number);
    setState(() {
      if (wasFavorite) {
        _favoriteNumbers.remove(_pokemon.number);
      } else {
        _favoriteNumbers.add(_pokemon.number);
      }
    });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.pokedexRed,
      body: SafeArea(
        child: Column(
          children: [
            const PokedexAppBar(),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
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
                        colors: [Colors.grey[100]!, Colors.white],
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
          PokemonCard(
            pokemon: _pokemon,
            isLoadingPokemon: _isLoading,
            pokemonNumber: _pokemon.number,
          ),
          const SizedBox(height: 20),
          ExchangeCard(
            dolarValue: _exchangeRate.value,
            pokemonDescription: _pokemon.description,
            pokemonCategory: _pokemon.category,
            isTranslating: _isTranslating,
            lastUpdate: _lastUpdate,
            onRefresh: () => _loadData(),
          ),
          const SizedBox(height: 20),
          ControlButtons(
            pokemon: _pokemon,
            canGoBack: _history.isNotEmpty,
            isFavorite: _favoriteNumbers.contains(_pokemon.number),
            onBack: _goBackInHistory,
            onToggleFavorite: _toggleFavorite,
          ),

          // Status da verificação
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.pokedexGray.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.sync,
                  size: 12,
                  color: AppTheme.pokedexGray,
                ),
                const SizedBox(width: 4),
                Text(
                  'Monitorando cotação a cada 10 segundos',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.pokedexGray,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // Última mudança
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Text(
              _lastChangeInfo,
              style: TextStyle(
                fontSize: 10,
                color: AppTheme.pokedexGray,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
