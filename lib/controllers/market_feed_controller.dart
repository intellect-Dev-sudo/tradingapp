import 'dart:async';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/stock_constants.dart';
import '../models/stock_model.dart';

class MarketFeedState {
  final Map<String, Stock> stocks;
  final int tickIntervalMs;
  final int totalTicksEmitted;

  const MarketFeedState({
    required this.stocks,
    required this.tickIntervalMs,
    required this.totalTicksEmitted,
  });

  MarketFeedState copyWith({
    Map<String, Stock>? stocks,
    int? tickIntervalMs,
    int? totalTicksEmitted,
  }) {
    return MarketFeedState(
      stocks: stocks ?? this.stocks,
      tickIntervalMs: tickIntervalMs ?? this.tickIntervalMs,
      totalTicksEmitted: totalTicksEmitted ?? this.totalTicksEmitted,
    );
  }
}

class MarketFeedController extends StateNotifier<MarketFeedState> {
  Timer? _timer;
  final Random _random = Random();

  MarketFeedController()
      : super(MarketFeedState(
          stocks: Map.from(StockConstants.initialStocks),
          tickIntervalMs: 300,
          totalTicksEmitted: 0,
        )) {
    _startFeed();
  }

  void _startFeed() {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: state.tickIntervalMs), (_) {
      _tick();
    });
  }

  void setTickIntervalInMs(int ms) {
    if (ms == state.tickIntervalMs) return;
    state = state.copyWith(tickIntervalMs: ms);
    _startFeed();
  }

  void _tick() {
    final symbols = StockConstants.availableSymbols;
    final stocksToUpdateCount = 1 + _random.nextInt(3);
    final updatedMap = Map<String, Stock>.from(state.stocks);

    for (int i = 0; i < stocksToUpdateCount; i++) {
      final symbol = symbols[_random.nextInt(symbols.length)];
      final currentStock = updatedMap[symbol];
      if (currentStock == null) continue;

      final percentageDelta = (_random.nextDouble() - 0.49) * 0.008;
      final rawNewLtp = currentStock.ltp * (1 + percentageDelta);
      final newLtp = (rawNewLtp * 100).roundToDouble() / 100;

      if (newLtp == currentStock.ltp) continue;

      final diff = newLtp - currentStock.previousClose;
      final change = (diff * 100).roundToDouble() / 100;
      final changePercent = ((change / currentStock.previousClose) * 100 * 100).roundToDouble() / 100;
      final tickDirection = newLtp > currentStock.ltp ? 1 : -1;

      updatedMap[symbol] = currentStock.copyWith(
        ltp: newLtp,
        change: change,
        changePercent: changePercent,
        tickDirection: tickDirection,
        lastUpdated: DateTime.now(),
      );
    }

    state = state.copyWith(
      stocks: updatedMap,
      totalTicksEmitted: state.totalTicksEmitted + 1,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final marketFeedProvider = StateNotifierProvider<MarketFeedController, MarketFeedState>((ref) {
  return MarketFeedController();
});

final stockProvider = Provider.family<Stock?, String>((ref, symbol) {
  final marketState = ref.watch(marketFeedProvider);
  return marketState.stocks[symbol];
});
