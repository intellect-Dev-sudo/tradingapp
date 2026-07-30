import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../controllers/market_feed_controller.dart';
import '../../controllers/wallet_controller.dart';
import '../../controllers/holdings_controller.dart';
import '../../models/order_model.dart';
import '../../core/utils/formatters.dart';

class BuySellTicketSheet extends ConsumerStatefulWidget {
  final String symbol;
  final OrderSide initialSide;

  const BuySellTicketSheet({
    super.key,
    required this.symbol,
    this.initialSide = OrderSide.buy,
  });

  static void show(BuildContext context, String symbol, {OrderSide side = OrderSide.buy}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BuySellTicketSheet(symbol: symbol, initialSide: side),
    );
  }

  @override
  ConsumerState<BuySellTicketSheet> createState() => _BuySellTicketSheetState();
}

class _BuySellTicketSheetState extends ConsumerState<BuySellTicketSheet> {
  late OrderSide _side;
  late TextEditingController _qtyController;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _side = widget.initialSide;
    _qtyController = TextEditingController(text: '1');
    _qtyController.addListener(_onQtyChanged);
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  double get _currentQty {
    return double.tryParse(_qtyController.text) ?? 0.0;
  }

  void _onQtyChanged() {
    setState(() {
      _validationError = null;
    });
  }

  void _updateQtyBy(double delta) {
    final newQty = (_currentQty + delta).clamp(1.0, 100000.0);
    _qtyController.text = Formatters.formatQuantity(newQty);
  }

  void _handleSubmit(double ltp) {
    final qty = _currentQty;
    final walletController = ref.read(walletProvider.notifier);

    final error = walletController.validateOrder(
      symbol: widget.symbol,
      side: _side,
      quantity: qty,
      ltp: ltp,
    );

    if (error != null) {
      setState(() {
        _validationError = error;
      });
      return;
    }

    final success = walletController.executeOrder(
      symbol: widget.symbol,
      side: _side,
      quantity: qty,
      ltp: ltp,
    );

    if (success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_side == OrderSide.buy ? "BUY" : "SELL"} order executed for $qty shares of ${widget.symbol} at ${Formatters.formatCurrency(ltp)}',
          ),
          backgroundColor: _side == OrderSide.buy ? const Color(0xFF00C853) : const Color(0xFFFF3B30),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final stock = ref.watch(stockProvider(widget.symbol));
    final walletState = ref.watch(walletProvider);
    final holding = ref.watch(holdingsProvider).holdings.where((h) => h.symbol == widget.symbol).firstOrNull;

    final ltp = stock?.ltp ?? 0.0;
    final orderValue = _currentQty * ltp;
    final isBuy = _side == OrderSide.buy;
    final primaryColor = isBuy ? const Color(0xFF00C853) : const Color(0xFFFF3B30);

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1E222D),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.symbol,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    stock?.companyName ?? '',
                    style: const TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Formatters.formatCurrency(ltp),
                    style: TextStyle(
                      color: stock != null && stock.isUp ? const Color(0xFF00C853) : const Color(0xFFFF3B30),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        '${Formatters.formatChange(stock?.change ?? 0.0)} (${Formatters.formatChangePercent(stock?.changePercent ?? 0.0)})',
                        style: TextStyle(
                          color: stock != null && stock.isUp ? const Color(0xFF00C853) : const Color(0xFFFF3B30),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF131722),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _side = OrderSide.buy;
                        _validationError = null;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        color: isBuy ? const Color(0xFF00C853) : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'BUY',
                        style: TextStyle(
                          color: isBuy ? Colors.white : Colors.white60,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _side = OrderSide.sell;
                        _validationError = null;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        color: !isBuy ? const Color(0xFFFF3B30) : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'SELL',
                        style: TextStyle(
                          color: !isBuy ? Colors.white : Colors.white60,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Available Balance: ${Formatters.formatCurrency(walletState.balance)}',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              Text(
                'Held: ${Formatters.formatQuantity(holding?.quantity ?? 0.0)} Qty',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _qtyController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    labelText: 'Quantity',
                    labelStyle: const TextStyle(color: Colors.white54),
                    filled: true,
                    fillColor: const Color(0xFF131722),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: primaryColor, width: 1.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: () => _updateQtyBy(-1),
                    icon: const Icon(Icons.remove, size: 18),
                    style: IconButton.styleFrom(backgroundColor: const Color(0xFF2A2E39)),
                  ),
                  IconButton.filledTonal(
                    onPressed: () => _updateQtyBy(1),
                    icon: const Icon(Icons.add, size: 18),
                    style: IconButton.styleFrom(backgroundColor: const Color(0xFF2A2E39)),
                  ),
                  IconButton.filledTonal(
                    onPressed: () => _updateQtyBy(5),
                    icon: const Text('+5', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    style: IconButton.styleFrom(backgroundColor: const Color(0xFF2A2E39)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF131722),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Approx Order Value',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                Text(
                  Formatters.formatCurrency(orderValue),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (_validationError != null)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFF3B30).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFF3B30), width: 0.8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Color(0xFFFF3B30), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _validationError!,
                      style: const TextStyle(color: Color(0xFFFF3B30), fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: ltp > 0 ? () => _handleSubmit(ltp) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              '${isBuy ? "PLACE BUY ORDER" : "PLACE SELL ORDER"} • ${Formatters.formatCurrency(orderValue)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
