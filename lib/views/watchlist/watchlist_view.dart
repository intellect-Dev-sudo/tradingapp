import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../controllers/watchlist_controller.dart';
import '../../core/constants/stock_constants.dart';
import '../../core/widgets/stock_row_widget.dart';
import '../ticket/buy_sell_ticket_sheet.dart';

class WatchlistView extends ConsumerWidget {
  const WatchlistView({super.key});

  void _showAddStockDialog(BuildContext context, WidgetRef ref, List<String> currentSymbols) {
    final available = StockConstants.availableSymbols.where((s) => !currentSymbols.contains(s)).toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E222D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Add Stock to Watchlist',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              if (available.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text('All available stocks are already in this watchlist',
                        style: TextStyle(color: Colors.white54)),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: available.length,
                    separatorBuilder: (ctx, idx) => const Divider(color: Color(0xFF2A2E39)),
                    itemBuilder: (ctx, idx) {
                      final symbol = available[idx];
                      final stock = StockConstants.initialStocks[symbol];
                      return ListTile(
                        title: Text(symbol, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        subtitle: Text(stock?.companyName ?? '', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                        trailing: IconButton(
                          icon: const Icon(Icons.add_circle, color: Color(0xFF00C853)),
                          onPressed: () {
                            ref.read(watchlistProvider.notifier).addStockToActive(symbol);
                            Navigator.of(ctx).pop();
                          },
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _showCreateWatchlistDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E222D),
        title: const Text('Create New Watchlist', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Watchlist Name (e.g. Tech Stocks)',
            hintStyle: TextStyle(color: Colors.white38),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white38)),
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF00C853))),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00C853)),
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                ref.read(watchlistProvider.notifier).createWatchlist(controller.text.trim());
                Navigator.of(ctx).pop();
              }
            },
            child: const Text('Create', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showWatchlistOptions(BuildContext context, WidgetRef ref, String id, String currentName) {
    final controller = TextEditingController(text: currentName);
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E222D),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.white70),
              title: const Text('Rename Watchlist', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.of(ctx).pop();
                showDialog(
                  context: context,
                  builder: (dialogCtx) => AlertDialog(
                    backgroundColor: const Color(0xFF1E222D),
                    title: const Text('Rename Watchlist', style: TextStyle(color: Colors.white)),
                    content: TextField(
                      controller: controller,
                      autofocus: true,
                      style: const TextStyle(color: Colors.white),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogCtx).pop(),
                        child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          if (controller.text.trim().isNotEmpty) {
                            ref.read(watchlistProvider.notifier).renameWatchlist(id, controller.text.trim());
                            Navigator.of(dialogCtx).pop();
                          }
                        },
                        child: const Text('Save'),
                      ),
                    ],
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Color(0xFFFF3B30)),
              title: const Text('Delete Watchlist', style: TextStyle(color: Color(0xFFFF3B30))),
              onTap: () {
                Navigator.of(ctx).pop();
                ref.read(watchlistProvider.notifier).deleteWatchlist(id);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watchlistState = ref.watch(watchlistProvider);
    final activeWatchlist = watchlistState.activeWatchlist;
    final symbols = activeWatchlist?.symbols ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFF131722),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E222D),
        elevation: 0,
        title: const Text('Watchlist', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            tooltip: 'Add Stock',
            onPressed: () => _showAddStockDialog(context, ref, symbols),
          ),
          IconButton(
            icon: const Icon(Icons.create_new_folder_outlined, color: Colors.white),
            tooltip: 'Create Watchlist',
            onPressed: () => _showCreateWatchlistDialog(context, ref),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            height: 48,
            color: const Color(0xFF1E222D),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: watchlistState.watchlists.length,
              itemBuilder: (context, index) {
                final wl = watchlistState.watchlists[index];
                final isActive = wl.id == watchlistState.activeWatchlistId;
                return Padding(
                  padding: const EdgeInsets.only(right: 8, top: 6, bottom: 6),
                  child: ChoiceChip(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(wl.name),
                        if (isActive && watchlistState.watchlists.length > 1) ...[
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () => _showWatchlistOptions(context, ref, wl.id, wl.name),
                            child: const Icon(Icons.more_vert, size: 14, color: Colors.white70),
                          ),
                        ],
                      ],
                    ),
                    selected: isActive,
                    selectedColor: const Color(0xFF2962FF),
                    backgroundColor: const Color(0xFF131722),
                    labelStyle: TextStyle(
                      color: isActive ? Colors.white : Colors.white60,
                      fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        ref.read(watchlistProvider.notifier).setActiveWatchlist(wl.id);
                      }
                    },
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: symbols.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.space_dashboard_outlined, size: 64, color: Colors.white24),
                        const SizedBox(height: 12),
                        Text(
                          'Your watchlist "${activeWatchlist?.name ?? ""}" is empty',
                          style: const TextStyle(color: Colors.white54, fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => _showAddStockDialog(context, ref, symbols),
                          icon: const Icon(Icons.add),
                          label: const Text('Add Stocks'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2962FF),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  )
                : ReorderableListView.builder(
                    itemCount: symbols.length,
                    // ignore: deprecated_member_use
                    onReorder: (oldIndex, newIndex) {
                      ref.read(watchlistProvider.notifier).reorderActiveWatchlist(oldIndex, newIndex);
                    },
                    itemBuilder: (context, index) {
                      final symbol = symbols[index];
                      return StockRowWidget(
                        key: ValueKey('wl_${activeWatchlist?.id}_$symbol'),
                        symbol: symbol,
                        onTap: () => BuySellTicketSheet.show(context, symbol),
                        leading: const Icon(Icons.drag_handle, color: Colors.white30, size: 20),
                        trailing: IconButton(
                          icon: const Icon(Icons.remove_circle_outline, color: Colors.white38, size: 20),
                          onPressed: () {
                            ref.read(watchlistProvider.notifier).removeStockFromActive(symbol);
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
