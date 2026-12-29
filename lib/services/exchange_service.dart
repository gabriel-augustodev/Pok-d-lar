import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/exchange_rate_model.dart';
import '../utils/constants.dart';

class ExchangeService {
  static double? _lastValue;
  static DateTime? _lastCheck;

  static Future<ExchangeRateModel> _fetchRateModel() async {
    // 1. Tenta AwesomeAPI (tempo real + variação %)
    try {
      final response = await http
          .get(Uri.parse(ApiConstants.awesomeApiUrl))
          .timeout(ApiConstants.apiTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final usdBrl = data['USDBRL'] as Map<String, dynamic>?;
        final bid = double.tryParse(usdBrl?['bid']?.toString() ?? '');
        final pctChange =
            double.tryParse(usdBrl?['pctChange']?.toString() ?? '');

        if (bid != null) {
          _lastCheck = DateTime.now();
          return ExchangeRateModel(
            value: bid,
            fromCurrency: 'USD',
            toCurrency: 'BRL',
            pctChange: pctChange,
          );
        }
      }
    } catch (_) {
      // Fallback para ExchangeRate-API abaixo
    }

    // 2. Fallback: ExchangeRate-API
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
        return ExchangeRateModel(
          value: rawRate.toDouble(),
          fromCurrency: 'USD',
          toCurrency: 'BRL',
        );
      } else {
        throw Exception('Erro ao obter cotação: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }

  static Future<ExchangeRateModel> fetchDollarRateModel() async {
    final model = await _fetchRateModel();
    _lastValue = model.value;
    return model;
  }

  static Future<double> fetchDollarRate() async {
    final model = await fetchDollarRateModel();
    return model.value;
  }

  static Future<ExchangeRateModel?> fetchDollarRateIfChanged() async {
    final model = await _fetchRateModel();

    if (_lastValue == null || _lastValue != model.value) {
      _lastValue = model.value;
      return model;
    }

    return null;
  }

  static double? getLastValue() => _lastValue;
  static DateTime? getLastCheck() => _lastCheck;
  static void resetLastValue() {
    _lastValue = null;
    _lastCheck = null;
  }
}
