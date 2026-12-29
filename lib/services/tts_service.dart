import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TTSService {
  static final FlutterTts _flutterTts = FlutterTts();
  static bool _isSpeaking = false;
  static bool _handlersConfigured = false;

  static void _ensureHandlersConfigured() {
    if (_handlersConfigured) return;
    _handlersConfigured = true;

    _flutterTts.setCompletionHandler(() {
      _isSpeaking = false;
    });

    _flutterTts.setErrorHandler((msg) {
      debugPrint('Erro no TTS: $msg');
      _isSpeaking = false;
    });
  }

  static Future<void> speakPokemonInfo({
    required String name,
    required String type,
    required String category,
    required String description,
    required BuildContext context,
  }) async {
    _ensureHandlersConfigured();

    try {
      if (_isSpeaking) {
        await _flutterTts.stop();
      }

      try {
        await _flutterTts.setLanguage("pt-BR");
      } catch (e) {
        debugPrint('Erro ao setar idioma pt-BR: $e');
        try {
          await _flutterTts.setLanguage("pt-PT");
        } catch (e) {
          debugPrint('Idioma português não disponível: $e');
        }
      }

      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setPitch(1.0);

      final textToSpeak = _buildTextToSpeak(
        name: name,
        type: type,
        category: category,
        description: description,
      );

      _isSpeaking = true;
      await _flutterTts.speak(textToSpeak);
    } catch (e) {
      debugPrint('Erro ao falar: $e');
      _isSpeaking = false;
      if (context.mounted) {
        _showErrorSnackBar(context, 'Erro ao reproduzir voz: $e');
      }
    }
  }

  static String _buildTextToSpeak({
    required String name,
    required String type,
    required String category,
    required String description,
  }) {
    final cleanCategory = category.replaceAll('Pokémon ', '');
    final buffer = StringBuffer();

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
