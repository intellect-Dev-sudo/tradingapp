# 021 Trading App - Flutter Assignment

A real-time, high-performance Flutter Trading Application built with **Riverpod (v2)** and **MVC Architecture**.

---

## Features Implemented

### 1. Watchlist
- **Multiple Watchlists**: Create, rename, delete, and switch between watchlists.
- **Stock Management**: Add any of the 10 target stocks (`RELIANCE`, `TCS`, `INFY`, `HDFCBANK`, `ICICIBANK`, `SBIN`, `ITC`, `LT`, `BHARTIARTL`, `AXISBANK`) via picker modal.
- **Drag-to-Reorder**: Reorder stock items smoothly via drag handle while price bindings remain intact.
- **Remove & Persistence**: Delete stocks or watchlists with automatic state persistence across app restarts.
- **Tap to Trade**: Tap any row to open the Buy/Sell ticket sheet pre-filled.

### 2. Live Prices Mimic (Mock Market Data Feed)
- **Continuous Real-Time Feed**: Powered by `MarketFeedController` producing continuous ticks for all 10 stocks.
- **Visual Flash**: Animated green highlight for price increases and red highlight for price drops.
- **Configurable Tick Rate / Stress Test**: Adjust feed tick rate on the fly (Normal 500ms, Fast 150ms, Stress Test 20ms = **50+ ticks/sec**).
- **High Efficiency Rendering**: Uses granular Riverpod sub-state selectors (`stockProvider(symbol)`) so price updates re-render only the affected row.

### 3. Buy/Sell Ticket
- **Pre-filled Ticket**: Pre-fills stock symbol and side when launched from Watchlist or Holdings.
- **Real-Time Order Value**: Live LTP updates with dynamic `Quantity x LTP` projected order calculation.
- **Margin & Balance Validation**: Strict validation against available wallet balance (Buy) and quantity held (Sell).
- **Decimal Safety**: Precise financial calculations with zero floating-point artifacts.
- **Order Execution**: Updates holdings (calculating weighted average price on Buy), adjusts wallet balance, and appends to Order History log.

### 4. Holdings & Portfolio
- **Aggregate Summary**: Real-time total invested capital, current portfolio value, and total P&L (₹ and %).
- **Dynamic Sorting**: Sort holdings by P&L (default descending), Symbol (A-Z), or Current Value.
- **Weighted Average Cost**: Automatically updates average cost on additional buys and removes holdings when quantity reaches zero on sell.

---

## Setup & Running Instructions

No complex setup is required. The project relies strictly on stable Flutter dependencies.

### Run App:
```bash
flutter pub get
flutter run
```

### Run Tests:
```bash
flutter test
```

### Analyze Code:
```bash
flutter analyze
```

---

## Architecture

This project follows a strict **MVC (Model-View-Controller)** pattern:

```
lib/
├── main.dart                      # App Entrypoint & ProviderScope
├── models/                        # Immutable Data Models & Serialization
│   ├── stock_model.dart
│   ├── watchlist_model.dart
│   ├── holding_model.dart
│   └── order_model.dart
├── controllers/                   # Riverpod Controllers (Business Logic & State)
│   ├── market_feed_controller.dart
│   ├── watchlist_controller.dart
│   ├── holdings_controller.dart
│   └── wallet_controller.dart
├── views/                         # UI Screens & Layouts
│   ├── main_navigation_view.dart
│   ├── watchlist/
│   │   └── watchlist_view.dart
│   ├── market_feed/
│   │   └── market_feed_view.dart
│   ├── holdings/
│   │   └── holdings_view.dart
│   ├── ticket/
│   │   └── buy_sell_ticket_sheet.dart
│   └── wallet/
│       └── wallet_orders_view.dart
└── core/                          # Services, Utilities, & Shared Widgets
    ├── constants/
    │   └── stock_constants.dart
    ├── services/
    │   └── storage_service.dart
    ├── utils/
    │   └── formatters.dart
    └── widgets/
        ├── stock_row_widget.dart
        └── price_flash_text.dart
```
