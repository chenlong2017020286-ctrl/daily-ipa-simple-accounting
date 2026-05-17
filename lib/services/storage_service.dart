import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction_model.dart';

class StorageService {
  static const _key = 'transactions';
  static const _balanceKey = 'balance';

  static Future<List<Transaction>> loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_key) ?? [];
    return data.map((s) => Transaction.fromJson(json.decode(s))).toList();
  }

  static Future<void> saveTransactions(List<Transaction> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    final data = transactions.map((t) => json.encode(t.toJson())).toList();
    await prefs.setStringList(_key, data);
  }

  static Future<void> addTransaction(Transaction t) async {
    final list = await loadTransactions();
    list.add(t);
    list.sort((a, b) => b.date.compareTo(a.date));
    await saveTransactions(list);
  }

  static Future<void> deleteTransaction(String id) async {
    final list = await loadTransactions();
    list.removeWhere((t) => t.id == id);
    await saveTransactions(list);
  }

  static Future<double> getBalance() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_balanceKey) ?? 0;
  }

  static Future<void> updateBalance(double delta) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getDouble(_balanceKey) ?? 0;
    await prefs.setDouble(_balanceKey, current + delta);
  }
}
