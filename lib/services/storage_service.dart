import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction.dart';

class StorageService {
  static const String _keyItemsCount = 'items_count';
  static const String _keyBalance = 'balance_dzd';
  static const String _keyTransactions = 'transactions';

  Future<void> saveData(int itemsCount, double balance) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyItemsCount, itemsCount);
    await prefs.setDouble(_keyBalance, balance);
  }

  Future<Map<String, dynamic>> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final itemsCount = prefs.getInt(_keyItemsCount) ?? 0;
    final balance = prefs.getDouble(_keyBalance) ?? 0.0;
    return {'itemsCount': itemsCount, 'balance': balance};
  }

  Future<void> saveTransactions(List<Transaction> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(
      transactions.map((t) => t.toJson()).toList(),
    );
    await prefs.setString(_keyTransactions, encoded);
  }

  Future<List<Transaction>> loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encoded = prefs.getString(_keyTransactions);
    if (encoded == null) return [];

    final List<dynamic> decoded = jsonDecode(encoded);
    return decoded.map((json) => Transaction.fromJson(json)).toList();
  }

  // Onboarding
  static const String _keySeenOnboarding = 'seen_onboarding';

  Future<void> setSeenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySeenOnboarding, true);
  }

  Future<bool> hasSeenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keySeenOnboarding) ?? false;
  }
}
