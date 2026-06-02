import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/expense.dart';

class ExpenseStorage {
  static const String _expenseKey = 'expenses';

  ExpenseStorage(this._preferences);

  final SharedPreferencesAsync _preferences;

  Future<List<Expense>> getExpenses() async {
    try {
      final String? data = await _preferences.getString(_expenseKey);
      if (data == null) return [];

      final List<dynamic> decoded = jsonDecode(data) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Expense.fromJson)
          .toList();
    } on FormatException catch (e) {
      // Stored data is corrupted — reset to a clean state
      await clearExpenses();
      throw ExpenseStorageException('Stored expense data is corrupted', e);
    } catch (e) {
      throw ExpenseStorageException('Failed to load expenses', e);
    }
  }

  Future<void> saveExpenses(List<Expense> expenses) async {
    try {
      final String encoded = jsonEncode(
        expenses.map((e) => e.toJson()).toList(),
      );
      await _preferences.setString(_expenseKey, encoded);
    } catch (e) {
      throw ExpenseStorageException('Failed to save expenses', e);
    }
  }

  Future<void> addExpense(Expense expense) async {
    final expenses = await getExpenses();
    expenses.add(expense);
    await saveExpenses(expenses);
  }

  Future<void> deleteExpense(String id) async {
    final expenses = await getExpenses();
    expenses.removeWhere((e) => e.id == id);
    await saveExpenses(expenses);
  }

  Future<void> clearExpenses() async {
    await _preferences.remove(_expenseKey);
  }
}

class ExpenseStorageException implements Exception {
  ExpenseStorageException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => cause != null
      ? 'ExpenseStorageException: $message (caused by: $cause)'
      : 'ExpenseStorageException: $message';
}