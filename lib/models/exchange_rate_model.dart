class ExchangeRateModel {
  final double value;
  final String fromCurrency;
  final String toCurrency;
  final double? pctChange;

  const ExchangeRateModel({
    required this.value,
    required this.fromCurrency,
    required this.toCurrency,
    this.pctChange,
  });

  String get formattedValue => 'R\$ ${value.toStringAsFixed(2)}';
  int get pokemonNumber => (value * 100).round();

  factory ExchangeRateModel.empty() {
    return const ExchangeRateModel(
      value: 0.0,
      fromCurrency: 'USD',
      toCurrency: 'BRL',
      pctChange: null,
    );
  }
}
