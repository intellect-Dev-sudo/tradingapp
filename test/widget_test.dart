import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tradingapp/main.dart';
import 'package:tradingapp/core/services/storage_service.dart';
import 'package:tradingapp/controllers/watchlist_controller.dart';

void main() {
  testWidgets('TradingApp smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storageService = await StorageService.init();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageServiceProvider.overrideWithValue(storageService),
        ],
        child: const TradingApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Verify main navigation bar items are present
    expect(find.text('Watchlist'), findsWidgets);
    expect(find.text('Live Prices'), findsWidgets);
    expect(find.text('Holdings'), findsWidgets);
    expect(find.text('Wallet'), findsWidgets);
  });
}
