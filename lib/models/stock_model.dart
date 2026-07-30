class Stock {
  final String symbol;
  final String companyName;
  final double ltp;
  final double previousClose;
  final double change;
  final double changePercent;
  final int tickDirection;
  final DateTime? lastUpdated;

  const Stock({
    required this.symbol,
    required this.companyName,
    required this.ltp,
    required this.previousClose,
    required this.change,
    required this.changePercent,
    this.tickDirection = 0,
    this.lastUpdated,
  });

  bool get isUp => change >= 0;

  Stock copyWith({
    String? symbol,
    String? companyName,
    double? ltp,
    double? previousClose,
    double? change,
    double? changePercent,
    int? tickDirection,
    DateTime? lastUpdated,
  }) {
    return Stock(
      symbol: symbol ?? this.symbol,
      companyName: companyName ?? this.companyName,
      ltp: ltp ?? this.ltp,
      previousClose: previousClose ?? this.previousClose,
      change: change ?? this.change,
      changePercent: changePercent ?? this.changePercent,
      tickDirection: tickDirection ?? this.tickDirection,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'companyName': companyName,
      'ltp': ltp,
      'previousClose': previousClose,
      'change': change,
      'changePercent': changePercent,
    };
  }

  factory Stock.fromJson(Map<String, dynamic> json) {
    return Stock(
      symbol: json['symbol'] as String,
      companyName: json['companyName'] as String,
      ltp: (json['ltp'] as num).toDouble(),
      previousClose: (json['previousClose'] as num).toDouble(),
      change: (json['change'] as num).toDouble(),
      changePercent: (json['changePercent'] as num).toDouble(),
    );
  }
}
