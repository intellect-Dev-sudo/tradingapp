import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/storage_service.dart';
import '../models/watchlist_model.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError('StorageService must be overridden in ProviderScope');
});

class WatchlistState {
  final List<Watchlist> watchlists;
  final String activeWatchlistId;

  const WatchlistState({
    required this.watchlists,
    required this.activeWatchlistId,
  });

  Watchlist? get activeWatchlist {
    try {
      return watchlists.firstWhere((w) => w.id == activeWatchlistId);
    } catch (_) {
      return watchlists.isNotEmpty ? watchlists.first : null;
    }
  }

  WatchlistState copyWith({
    List<Watchlist>? watchlists,
    String? activeWatchlistId,
  }) {
    return WatchlistState(
      watchlists: watchlists ?? this.watchlists,
      activeWatchlistId: activeWatchlistId ?? this.activeWatchlistId,
    );
  }
}

class WatchlistController extends StateNotifier<WatchlistState> {
  final StorageService _storageService;

  WatchlistController(this._storageService)
      : super(const WatchlistState(watchlists: [], activeWatchlistId: '')) {
    _loadFromStorage();
  }

  void _loadFromStorage() {
    final saved = _storageService.getWatchlists();
    if (saved != null && saved.isNotEmpty) {
      state = WatchlistState(
        watchlists: saved,
        activeWatchlistId: saved.first.id,
      );
    } else {
      final defaultList = [
        const Watchlist(
          id: 'wl_1',
          name: 'Main Watchlist',
          symbols: ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK', 'ICICIBANK'],
        ),
        const Watchlist(
          id: 'wl_2',
          name: 'Banking & Financials',
          symbols: ['HDFCBANK', 'ICICIBANK', 'SBIN', 'AXISBANK'],
        ),
      ];
      state = WatchlistState(
        watchlists: defaultList,
        activeWatchlistId: 'wl_1',
      );
      _saveToStorage();
    }
  }

  void setActiveWatchlist(String id) {
    state = state.copyWith(activeWatchlistId: id);
  }

  void createWatchlist(String name) {
    final newId = 'wl_${DateTime.now().millisecondsSinceEpoch}';
    final newWl = Watchlist(id: newId, name: name.trim(), symbols: []);
    final updated = [...state.watchlists, newWl];
    state = state.copyWith(watchlists: updated, activeWatchlistId: newId);
    _saveToStorage();
  }

  void renameWatchlist(String id, String newName) {
    final updated = state.watchlists.map((w) {
      if (w.id == id) {
        return w.copyWith(name: newName.trim());
      }
      return w;
    }).toList();
    state = state.copyWith(watchlists: updated);
    _saveToStorage();
  }

  void deleteWatchlist(String id) {
    if (state.watchlists.length <= 1) return;
    final updated = state.watchlists.where((w) => w.id != id).toList();
    final newActiveId = id == state.activeWatchlistId ? updated.first.id : state.activeWatchlistId;
    state = state.copyWith(watchlists: updated, activeWatchlistId: newActiveId);
    _saveToStorage();
  }

  void addStockToActive(String symbol) {
    final active = state.activeWatchlist;
    if (active == null || active.symbols.contains(symbol)) return;

    final updatedSymbols = [...active.symbols, symbol];
    _updateActiveWatchlistSymbols(updatedSymbols);
  }

  void removeStockFromActive(String symbol) {
    final active = state.activeWatchlist;
    if (active == null) return;

    final updatedSymbols = active.symbols.where((s) => s != symbol).toList();
    _updateActiveWatchlistSymbols(updatedSymbols);
  }

  void reorderActiveWatchlist(int oldIndex, int newIndex) {
    final active = state.activeWatchlist;
    if (active == null) return;

    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final symbols = List<String>.from(active.symbols);
    final item = symbols.removeAt(oldIndex);
    symbols.insert(newIndex, item);

    _updateActiveWatchlistSymbols(symbols);
  }

  void _updateActiveWatchlistSymbols(List<String> symbols) {
    final activeId = state.activeWatchlistId;
    final updated = state.watchlists.map((w) {
      if (w.id == activeId) {
        return w.copyWith(symbols: symbols);
      }
      return w;
    }).toList();

    state = state.copyWith(watchlists: updated);
    _saveToStorage();
  }

  void _saveToStorage() {
    _storageService.saveWatchlists(state.watchlists);
  }
}

final watchlistProvider = StateNotifierProvider<WatchlistController, WatchlistState>((ref) {
  final storageService = ref.watch(storageServiceProvider);
  return WatchlistController(storageService);
});
