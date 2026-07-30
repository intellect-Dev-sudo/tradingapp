import 'package:flutter_test/flutter_test.dart';
import 'package:tradingapp/models/holding_model.dart';
import 'package:tradingapp/models/order_model.dart';
import 'package:tradingapp/models/watchlist_model.dart';
import 'package:tradingapp/core/utils/formatters.dart';

void main() {
  group('Trading App Models & Business Logic Unit Tests', () {
    test('Holding P&L and Weighted Average Calculation', () {
      final holding = const Holding(
        symbol: 'RELIANCE',
        quantity: 10.0,
        avgCost: 2000.00,
      );

      expect(holding.totalCost, equals(20000.00));
      expect(holding.currentValue(2500.00), equals(25000.00));
      expect(holding.pnlAmount(2500.00), equals(5000.00));
      expect(holding.pnlPercent(2500.00), equals(25.0));

      // Test loss scenario
      expect(holding.currentValue(1800.00), equals(18000.00));
      expect(holding.pnlAmount(1800.00), equals(-2000.00));
      expect(holding.pnlPercent(1800.00), equals(-10.0));
    });

    test('OrderModel calculations and serialization', () {
      final now = DateTime.now();
      final order = OrderModel(
        id: 'ord_123',
        symbol: 'TCS',
        side: OrderSide.buy,
        quantity: 5.0,
        price: 3800.00,
        timestamp: now,
      );

      expect(order.totalAmount, equals(19000.00));

      final json = order.toJson();
      final restored = OrderModel.fromJson(json);

      expect(restored.id, equals(order.id));
      expect(restored.symbol, equals(order.symbol));
      expect(restored.side, equals(OrderSide.buy));
      expect(restored.quantity, equals(5.0));
      expect(restored.price, equals(3800.00));
    });

    test('Watchlist model copyWith & JSON conversion', () {
      final wl = const Watchlist(
        id: 'wl_1',
        name: 'Tech',
        symbols: ['TCS', 'INFY'],
      );

      final updated = wl.copyWith(name: 'IT Sector', symbols: ['TCS', 'INFY', 'RELIANCE']);
      expect(updated.name, equals('IT Sector'));
      expect(updated.symbols.length, equals(3));

      final json = updated.toJson();
      final restored = Watchlist.fromJson(json);
      expect(restored.id, equals('wl_1'));
      expect(restored.name, equals('IT Sector'));
      expect(restored.symbols, equals(['TCS', 'INFY', 'RELIANCE']));
    });

    test('Formatters test', () {
      expect(Formatters.formatCurrency(1234.50), contains('1,234.50'));
      expect(Formatters.formatChange(10.5), equals('+10.50'));
      expect(Formatters.formatChange(-5.2), equals('-5.20'));
      expect(Formatters.formatChangePercent(2.5), equals('+2.50%'));
      expect(Formatters.formatQuantity(10.0), equals('10'));
      expect(Formatters.formatQuantity(10.5), equals('10.50'));
    });
  });
}
