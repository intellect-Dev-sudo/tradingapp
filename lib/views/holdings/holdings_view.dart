import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../controllers/holdings_controller.dart';
import '../../controllers/market_feed_controller.dart';
import '../../core/utils/formatters.dart';
import '../ticket/buy_sell_ticket_sheet.dart';

class HoldingsView extends ConsumerWidget {
  const HoldingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(portfolioSummaryProvider);
    final sortedHoldings = ref.watch(sortedHoldingsProvider);
    final holdingsState = ref.watch(holdingsProvider);
    final marketState = ref.watch(marketFeedProvider);

    final isTotalPnlUp = summary.totalPnl >= 0;
    final pnlColor = isTotalPnlUp ? const Color(0xFF00C853) : const Color(0xFFFF3B30);

    return Scaffold(
      backgroundColor: const Color(0xFF131722),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E222D),
        elevation: 0,
        title: const Text('Holdings & Portfolio', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF1E222D),
                  const Color(0xFF1E222D).withValues(alpha: 0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF2A2E39)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Invested', style: TextStyle(color: Colors.white54, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(
                          Formatters.formatCurrency(summary.totalInvested),
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Current Value', style: TextStyle(color: Colors.white54, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(
                          Formatters.formatCurrency(summary.currentValue),
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(color: Color(0xFF2A2E39), height: 1),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Profit / Loss', style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500)),
                    Row(
                      children: [
                        Text(
                          '${Formatters.formatChange(summary.totalPnl)} (${Formatters.formatChangePercent(summary.totalPnlPercent)})',
                          style: TextStyle(
                            color: pnlColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (sortedHoldings.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Text(
                    '${sortedHoldings.length} Holdings',
                    style: const TextStyle(color: Colors.white54, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  const Text('Sort by: ', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  PopupMenuButton<HoldingSortOption>(
                    initialValue: holdingsState.sortOption,
                    color: const Color(0xFF1E222D),
                    onSelected: (option) {
                      ref.read(holdingsProvider.notifier).setSortOption(option);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E222D),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFF2A2E39)),
                      ),
                      child: Row(
                        children: [
                          Text(
                            _sortLabel(holdingsState.sortOption),
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
                          ),
                          Icon(
                            holdingsState.isSortAscending ? Icons.arrow_upward : Icons.arrow_downward,
                            size: 14,
                            color: const Color(0xFF2962FF),
                          ),
                        ],
                      ),
                    ),
                    itemBuilder: (ctx) => [
                      const PopupMenuItem(value: HoldingSortOption.pnl, child: Text('P&L', style: TextStyle(color: Colors.white))),
                      const PopupMenuItem(value: HoldingSortOption.symbol, child: Text('Symbol', style: TextStyle(color: Colors.white))),
                      const PopupMenuItem(value: HoldingSortOption.currentValue, child: Text('Current Value', style: TextStyle(color: Colors.white))),
                    ],
                  ),
                ],
              ),
            ),
          Expanded(
            child: sortedHoldings.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.account_balance_wallet_outlined, size: 64, color: Colors.white24),
                        const SizedBox(height: 12),
                        const Text('No Holdings Found', style: TextStyle(color: Colors.white54, fontSize: 16)),
                        const SizedBox(height: 6),
                        const Text('Buy stocks from Watchlist or Live Market to get started', style: TextStyle(color: Colors.white38, fontSize: 12)),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: sortedHoldings.length,
                    itemBuilder: (context, index) {
                      final holding = sortedHoldings[index];
                      final stock = marketState.stocks[holding.symbol];
                      final ltp = stock?.ltp ?? holding.avgCost;
                      final pnlAmount = holding.pnlAmount(ltp);
                      final pnlPercent = holding.pnlPercent(ltp);
                      final isUp = pnlAmount >= 0;
                      final color = isUp ? const Color(0xFF00C853) : const Color(0xFFFF3B30);
                      final rowBgColor = color.withValues(alpha: 0.08);

                      return InkWell(
                        onTap: () => BuySellTicketSheet.show(context, holding.symbol),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: rowBgColor,
                            border: const Border(bottom: BorderSide(color: Color(0xFF2A2E39), width: 0.5)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      holding.symbol,
                                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${Formatters.formatQuantity(holding.quantity)} Qty • Avg ${Formatters.formatCurrency(holding.avgCost)}',
                                      style: const TextStyle(color: Colors.white54, fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Row(
                                    children: [
                                      const Text('LTP: ', style: TextStyle(color: Colors.white38, fontSize: 11)),
                                      Text(
                                        ltp.toStringAsFixed(2),
                                        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${Formatters.formatChange(pnlAmount)} (${Formatters.formatChangePercent(pnlPercent)})',
                                    style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _sortLabel(HoldingSortOption option) {
    switch (option) {
      case HoldingSortOption.pnl:
        return 'P&L';
      case HoldingSortOption.symbol:
        return 'Symbol';
      case HoldingSortOption.currentValue:
        return 'Value';
    }
  }
}
