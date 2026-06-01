import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/expense.dart';

class ExpenseStorage {
  static const String _expenseKey = 'expenses';

  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  Future<List<Expense>> getExpenses() async {
    final String? data = await _preferences.getString(_expenseKey);

    if (data == null) {
      return [];
    }

    final List<dynamic> decodedData = jsonDecode(data);

    return decodedData
        .map((item) => Expense.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveExpenses(List<Expense> expenses) async {
    final String encodedData = jsonEncode(
      expenses.map((expense) => expense.toJson()).toList(),
    );

    await _preferences.setString(_expenseKey, encodedData);
  }
}