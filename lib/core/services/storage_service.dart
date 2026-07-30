import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/watchlist_model.dart';
import '../../models/holding_model.dart';
import '../../models/order_model.dart';

class StorageService {
  static const String _keyWatchlists = 'watchlists_data';
  static const String _keyHoldings = 'holdings_data';
  static const String _keyWalletBalance = 'wallet_balance';
  static const String _keyOrderHistory = 'order_history';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  List<Watchlist>? getWatchlists() {
    final String? raw = _prefs.getString(_keyWatchlists);
    if (raw == null || raw.isEmpty) return null;
    try {
      final List decoded = jsonDecode(raw);
      return decoded.map((e) => Watchlist.fromJson(e)).toList();
    } catch (_) {
      return null;
    }
  }

  Future<bool> saveWatchlists(List<Watchlist> watchlists) async {
    final raw = jsonEncode(watchlists.map((w) => w.toJson()).toList());
    return await _prefs.setString(_keyWatchlists, raw);
  }

  List<Holding>? getHoldings() {
    final String? raw = _prefs.getString(_keyHoldings);
    if (raw == null || raw.isEmpty) return null;
    try {
      final List decoded = jsonDecode(raw);
      return decoded.map((e) => Holding.fromJson(e)).toList();
    } catch (_) {
      return null;
    }
  }

  Future<bool> saveHoldings(List<Holding> holdings) async {
    final raw = jsonEncode(holdings.map((h) => h.toJson()).toList());
    return await _prefs.setString(_keyHoldings, raw);
  }

  double? getWalletBalance() {
    return _prefs.getDouble(_keyWalletBalance);
  }

  Future<bool> saveWalletBalance(double balance) async {
    return await _prefs.setDouble(_keyWalletBalance, balance);
  }

  List<OrderModel>? getOrders() {
    final String? raw = _prefs.getString(_keyOrderHistory);
    if (raw == null || raw.isEmpty) return null;
    try {
      final List decoded = jsonDecode(raw);
      return decoded.map((e) => OrderModel.fromJson(e)).toList();
    } catch (_) {
      return null;
    }
  }

  Future<bool> saveOrders(List<OrderModel> orders) async {
    final raw = jsonEncode(orders.map((o) => o.toJson()).toList());
    return await _prefs.setString(_keyOrderHistory, raw);
  }

  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
