import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class ExchangeService {
  static double? _lastValue; // Armazena o último valor
  static DateTime? _lastCheck; // Armazena a última verificação

  static Future<double> _fetchRateValue() async {
    try {
      final response = await http
          .get(Uri.parse(ApiConstants.exchangeApiUrl))
          .timeout(ApiConstants.apiTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final rawRate = data['rates']?['BRL'];
        if (rawRate is! num) {
          throw Exception('Formato inesperado da cotação');
        }
        _lastCheck = DateTime.now();
        return rawRate.toDouble();
      } else {
        throw Exception('Erro ao obter cotação: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }

  static Future<double> fetchDollarRate() async {
    final newValue = await _fetchRateValue();
    _lastValue = newValue;
    return newValue;
  }

  // Método que só retorna se houve mudança
  static Future<double?> fetchDollarRateIfChanged() async {
    final newValue = await _fetchRateValue();

    if (_lastValue == null || _lastValue != newValue) {
      _lastValue = newValue;
      return newValue; // Retorna o novo valor (houve mudança)
    }

    return null; // Nenhuma mudança
  }

  static double? getLastValue() => _lastValue;
  static DateTime? getLastCheck() => _lastCheck;
  static void resetLastValue() {
    _lastValue = null;
    _lastCheck = null;
  }
}
