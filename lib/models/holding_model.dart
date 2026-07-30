class Holding {
  final String symbol;
  final double quantity;
  final double avgCost;

  const Holding({
    required this.symbol,
    required this.quantity,
    required this.avgCost,
  });

  double currentValue(double currentLtp) => quantity * currentLtp;

  double get totalCost => quantity * avgCost;

  double pnlAmount(double currentLtp) => currentValue(currentLtp) - totalCost;

  double pnlPercent(double currentLtp) {
    if (totalCost == 0) return 0.0;
    return (pnlAmount(currentLtp) / totalCost) * 100;
  }

  Holding copyWith({
    String? symbol,
    double? quantity,
    double? avgCost,
  }) {
    return Holding(
      symbol: symbol ?? this.symbol,
      quantity: quantity ?? this.quantity,
      avgCost: avgCost ?? this.avgCost,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'quantity': quantity,
      'avgCost': avgCost,
    };
  }

  factory Holding.fromJson(Map<String, dynamic> json) {
    return Holding(
      symbol: json['symbol'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      avgCost: (json['avgCost'] as num).toDouble(),
    );
  }
}
