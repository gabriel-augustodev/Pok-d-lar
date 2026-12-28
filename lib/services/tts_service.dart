import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter/material.dart';

class TTSService {
  static final FlutterTts _flutterTts = FlutterTts();
  static bool _isSpeaking = false;
  static bool _isAvailable = true;

  // Remova o método init() e use diretamente as configurações quando for falar

  static Future<void> speakPokemonInfo({
    required String name,
    required String type,
    required String category,
    required String description,
    required BuildContext context,
  }) async {
    if (!_isAvailable) {
      _showErrorSnackBar(
          context, 'Sistema de voz não disponível neste dispositivo');
      return;
    }

    try {
      // Para se já estiver falando
      if (_isSpeaking) {
        await _flutterTts.stop();
      }

      // Configurar idioma para português
      try {
        await _flutterTts.setLanguage("pt-BR");
      } catch (e) {
        print('Erro ao setar idioma: $e');
        // Tenta português de Portugal
        try {
          await _flutterTts.setLanguage("pt-PT");
        } catch (e) {
          print('Idioma português não disponível');
        }
      }

      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setPitch(1.0);

      // Construir o texto que será lido
      String textToSpeak = _buildTextToSpeak(
        name: name,
        type: type,
        category: category,
        description: description,
      );

      // Iniciar a fala
      _isSpeaking = true;
      await _flutterTts.speak(textToSpeak);

      // Quando terminar de falar
      _flutterTts.setCompletionHandler(() {
        _isSpeaking = false;
      });

      // Em caso de erro
      _flutterTts.setErrorHandler((msg) {
        print('Erro no TTS: $msg');
        _isSpeaking = false;
      });
    } catch (e) {
      print('Erro ao falar: $e');
      _isSpeaking = false;
      _showErrorSnackBar(context, 'Erro ao reproduzir voz: $e');
    }
  }

  static String _buildTextToSpeak({
    required String name,
    required String type,
    required String category,
    required String description,
  }) {
    // Remove "Pokémon " do início da categoria se existir
    String cleanCategory = category.replaceAll('Pokémon ', '');

    // Constrói a frase completa
    StringBuffer buffer = StringBuffer();

    buffer.write('$name, ');
    buffer.write('um Pokémon do tipo $type, ');

    if (cleanCategory.isNotEmpty && cleanCategory != name) {
      buffer.write('da categoria $cleanCategory, ');
    }

    buffer.write(description);

    return buffer.toString();
  }

  static Future<void> stop() async {
    if (_isSpeaking) {
      await _flutterTts.stop();
      _isSpeaking = false;
    }
  }

  static void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
