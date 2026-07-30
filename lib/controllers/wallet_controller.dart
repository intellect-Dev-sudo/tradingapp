import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/storage_service.dart';
import '../models/order_model.dart';
import 'holdings_controller.dart';
import 'watchlist_controller.dart';

class WalletState {
  final double balance;
  final List<OrderModel> orders;

  const WalletState({
    required this.balance,
    required this.orders,
  });

  WalletState copyWith({
    double? balance,
    List<OrderModel>? orders,
  }) {
    return WalletState(
      balance: balance ?? this.balance,
      orders: orders ?? this.orders,
    );
  }
}

class WalletController extends StateNotifier<WalletState> {
  final StorageService _storageService;
  final HoldingsController _holdingsController;

  WalletController(this._storageService, this._holdingsController)
      : super(const WalletState(balance: 100000.00, orders: [])) {
    _loadFromStorage();
  }

  void _loadFromStorage() {
    final savedBalance = _storageService.getWalletBalance();
    final savedOrders = _storageService.getOrders();

    state = WalletState(
      balance: savedBalance ?? 100000.00,
      orders: savedOrders ?? [],
    );
  }

  String? validateOrder({
    required String symbol,
    required OrderSide side,
    required double quantity,
    required double ltp,
  }) {
    if (quantity <= 0) {
      return 'Quantity must be greater than 0';
    }

    final totalOrderValue = quantity * ltp;

    if (side == OrderSide.buy) {
      if (totalOrderValue > state.balance) {
        return 'Insufficient margin balance. Required: ₹${totalOrderValue.toStringAsFixed(2)}, Available: ₹${state.balance.toStringAsFixed(2)}';
      }
    } else {
      final holding = _holdingsController.getHoldingForSymbol(symbol);
      final qtyHeld = holding?.quantity ?? 0.0;
      if (quantity > qtyHeld) {
        return 'Insufficient shares held. Attempted to sell: $quantity, Held: $qtyHeld';
      }
    }

    return null;
  }

  bool executeOrder({
    required String symbol,
    required OrderSide side,
    required double quantity,
    required double ltp,
  }) {
    final validationError = validateOrder(
      symbol: symbol,
      side: side,
      quantity: quantity,
      ltp: ltp,
    );

    if (validationError != null) return false;

    final totalValue = (quantity * ltp * 100).roundToDouble() / 100;
    double newBalance = state.balance;

    if (side == OrderSide.buy) {
      newBalance -= totalValue;
      _holdingsController.addOrUpdateBuyOrder(symbol, quantity, ltp);
    } else {
      newBalance += totalValue;
      _holdingsController.processSellOrder(symbol, quantity);
    }

    final newOrder = OrderModel(
      id: 'ord_${DateTime.now().millisecondsSinceEpoch}',
      symbol: symbol,
      side: side,
      quantity: quantity,
      price: ltp,
      timestamp: DateTime.now(),
    );

    final updatedOrders = [newOrder, ...state.orders];
    state = WalletState(balance: newBalance, orders: updatedOrders);

    _saveToStorage();
    return true;
  }

  void resetWalletBalance(double newBalance) {
    state = state.copyWith(balance: newBalance);
    _storageService.saveWalletBalance(newBalance);
  }

  void _saveToStorage() {
    _storageService.saveWalletBalance(state.balance);
    _storageService.saveOrders(state.orders);
  }
}

final walletProvider = StateNotifierProvider<WalletController, WalletState>((ref) {
  final storageService = ref.watch(storageServiceProvider);
  final holdingsController = ref.watch(holdingsProvider.notifier);
  return WalletController(storageService, holdingsController);
});
