import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/storage_service.dart';
import '../models/holding_model.dart';
import 'market_feed_controller.dart';
import 'watchlist_controller.dart';

enum HoldingSortOption { pnl, symbol, currentValue }

class HoldingsState {
  final List<Holding> holdings;
  final HoldingSortOption sortOption;
  final bool isSortAscending;

  const HoldingsState({
    required this.holdings,
    this.sortOption = HoldingSortOption.pnl,
    this.isSortAscending = false,
  });

  HoldingsState copyWith({
    List<Holding>? holdings,
    HoldingSortOption? sortOption,
    bool? isSortAscending,
  }) {
    return HoldingsState(
      holdings: holdings ?? this.holdings,
      sortOption: sortOption ?? this.sortOption,
      isSortAscending: isSortAscending ?? this.isSortAscending,
    );
  }
}

class HoldingsController extends StateNotifier<HoldingsState> {
  final StorageService _storageService;

  HoldingsController(this._storageService) : super(const HoldingsState(holdings: [])) {
    _loadFromStorage();
  }

  void _loadFromStorage() {
    final saved = _storageService.getHoldings();
    if (saved != null) {
      state = state.copyWith(holdings: saved);
    }
  }

  Holding? getHoldingForSymbol(String symbol) {
    try {
      return state.holdings.firstWhere((h) => h.symbol == symbol);
    } catch (_) {
      return null;
    }
  }

  void addOrUpdateBuyOrder(String symbol, double quantity, double price) {
    final existing = getHoldingForSymbol(symbol);
    List<Holding> updatedList = List.from(state.holdings);

    if (existing != null) {
      final totalExistingCost = existing.quantity * existing.avgCost;
      final totalNewCost = quantity * price;
      final newQty = existing.quantity + quantity;
      final newAvgCost = (totalExistingCost + totalNewCost) / newQty;

      final index = updatedList.indexWhere((h) => h.symbol == symbol);
      updatedList[index] = existing.copyWith(
        quantity: newQty,
        avgCost: (newAvgCost * 100).roundToDouble() / 100,
      );
    } else {
      updatedList.add(Holding(
        symbol: symbol,
        quantity: quantity,
        avgCost: (price * 100).roundToDouble() / 100,
      ));
    }

    state = state.copyWith(holdings: updatedList);
    _saveToStorage();
  }

  void processSellOrder(String symbol, double quantity) {
    final existing = getHoldingForSymbol(symbol);
    if (existing == null) return;

    List<Holding> updatedList = List.from(state.holdings);
    final remainingQty = existing.quantity - quantity;

    if (remainingQty <= 0.0001) {
      updatedList.removeWhere((h) => h.symbol == symbol);
    } else {
      final index = updatedList.indexWhere((h) => h.symbol == symbol);
      updatedList[index] = existing.copyWith(quantity: remainingQty);
    }

    state = state.copyWith(holdings: updatedList);
    _saveToStorage();
  }

  void setSortOption(HoldingSortOption option) {
    if (state.sortOption == option) {
      state = state.copyWith(isSortAscending: !state.isSortAscending);
    } else {
      state = state.copyWith(sortOption: option, isSortAscending: false);
    }
  }

  void _saveToStorage() {
    _storageService.saveHoldings(state.holdings);
  }
}

final holdingsProvider = StateNotifierProvider<HoldingsController, HoldingsState>((ref) {
  final storageService = ref.watch(storageServiceProvider);
  return HoldingsController(storageService);
});

class PortfolioSummary {
  final double totalInvested;
  final double currentValue;
  final double totalPnl;
  final double totalPnlPercent;

  const PortfolioSummary({
    required this.totalInvested,
    required this.currentValue,
    required this.totalPnl,
    required this.totalPnlPercent,
  });
}

final portfolioSummaryProvider = Provider<PortfolioSummary>((ref) {
  final holdingsState = ref.watch(holdingsProvider);
  final marketState = ref.watch(marketFeedProvider);

  double totalInvested = 0.0;
  double currentValue = 0.0;

  for (final holding in holdingsState.holdings) {
    final stock = marketState.stocks[holding.symbol];
    final ltp = stock?.ltp ?? holding.avgCost;

    totalInvested += holding.totalCost;
    currentValue += holding.currentValue(ltp);
  }

  final totalPnl = currentValue - totalInvested;
  final totalPnlPercent = totalInvested > 0 ? (totalPnl / totalInvested) * 100 : 0.0;

  return PortfolioSummary(
    totalInvested: totalInvested,
    currentValue: currentValue,
    totalPnl: totalPnl,
    totalPnlPercent: totalPnlPercent,
  );
});

final sortedHoldingsProvider = Provider<List<Holding>>((ref) {
  final holdingsState = ref.watch(holdingsProvider);
  final marketState = ref.watch(marketFeedProvider);

  final holdings = List<Holding>.from(holdingsState.holdings);

  holdings.sort((a, b) {
    final stockA = marketState.stocks[a.symbol];
    final stockB = marketState.stocks[b.symbol];
    final ltpA = stockA?.ltp ?? a.avgCost;
    final ltpB = stockB?.ltp ?? b.avgCost;

    int cmp = 0;
    switch (holdingsState.sortOption) {
      case HoldingSortOption.pnl:
        cmp = a.pnlAmount(ltpA).compareTo(b.pnlAmount(ltpB));
        break;
      case HoldingSortOption.symbol:
        cmp = a.symbol.compareTo(b.symbol);
        break;
      case HoldingSortOption.currentValue:
        cmp = a.currentValue(ltpA).compareTo(b.currentValue(ltpB));
        break;
    }

    return holdingsState.isSortAscending ? cmp : -cmp;
  });

  return holdings;
});
