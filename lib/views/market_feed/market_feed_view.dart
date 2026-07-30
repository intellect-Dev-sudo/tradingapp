import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../controllers/market_feed_controller.dart';
import '../../core/constants/stock_constants.dart';
import '../../core/widgets/stock_row_widget.dart';
import '../ticket/buy_sell_ticket_sheet.dart';

class MarketFeedView extends ConsumerWidget {
  const MarketFeedView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final marketState = ref.watch(marketFeedProvider);
    final currentSpeedMs = marketState.tickIntervalMs;

    return Scaffold(
      backgroundColor: const Color(0xFF131722),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E222D),
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Live Market Feed', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            Text('All 10 Stocks • Continuous Mock Ticks', style: TextStyle(color: Colors.white54, fontSize: 11)),
          ],
        ),
        actions: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: currentSpeedMs <= 50 ? const Color(0xFFFF3B30).withValues(alpha: 0.2) : const Color(0xFF00C853).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: currentSpeedMs <= 50 ? const Color(0xFFFF3B30) : const Color(0xFF00C853),
                  width: 1,
                ),
              ),
              child: Text(
                '${marketState.totalTicksEmitted} Ticks',
                style: TextStyle(
                  color: currentSpeedMs <= 50 ? const Color(0xFFFF3B30) : const Color(0xFF00C853),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: const Color(0xFF1E222D),
            child: Row(
              children: [
                const Icon(Icons.speed, color: Colors.white70, size: 20),
                const SizedBox(width: 8),
                const Text('Tick Speed:', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
                const Spacer(),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 500, label: Text('Normal')),
                    ButtonSegment(value: 150, label: Text('Fast')),
                    ButtonSegment(value: 20, label: Text('Stress (50+/s)')),
                  ],
                  selected: {currentSpeedMs},
                  onSelectionChanged: (set) {
                    ref.read(marketFeedProvider.notifier).setTickIntervalInMs(set.first);
                  },
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) {
                        return const Color(0xFF2962FF);
                      }
                      return const Color(0xFF131722);
                    }),
                    foregroundColor: WidgetStateProperty.all(Colors.white),
                    textStyle: WidgetStateProperty.all(const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: StockConstants.availableSymbols.length,
              itemBuilder: (context, index) {
                final symbol = StockConstants.availableSymbols[index];
                return StockRowWidget(
                  key: ValueKey('feed_$symbol'),
                  symbol: symbol,
                  onTap: () => BuySellTicketSheet.show(context, symbol),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
