import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/expense.dart';
import '../services/expense_storage.dart';
import 'expense_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.storage});

  final ExpenseStorage storage;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Expense> _expenses = [];
  bool _isLoading = true;
  String? _errorMessage;

  static final _dateFormat = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    try {
      final expenses = await widget.storage.getExpenses();
      if (!mounted) return;
      setState(() {
        _expenses = expenses;
        _isLoading = false;
      });
    } on ExpenseStorageException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    }
  }

  Future<void> _addExpense() async {
    final Expense? newExpense = await Navigator.push<Expense>(
      context,
      MaterialPageRoute(builder: (_) => const ExpenseFormScreen()),
    );

    if (newExpense == null) return;

    try {
      await widget.storage.addExpense(newExpense);
      setState(() => _expenses.add(newExpense));
    } on ExpenseStorageException {
      _showErrorSnackBar('Failed to save expense');
    }
  }

  Future<void> _editExpense(Expense original) async {
    final Expense? updated = await Navigator.push<Expense>(
      context,
      MaterialPageRoute(builder: (_) => ExpenseFormScreen(expense: original)),
    );

    if (updated == null) return;

    // Build the new list from identity, not a stale index
    final updatedList = [
      for (final e in _expenses) e.id == original.id ? updated : e,
    ];

    try {
      await widget.storage.saveExpenses(updatedList);
      setState(() => _expenses = updatedList);
    } on ExpenseStorageException {
      _showErrorSnackBar('Failed to update expense');
    }
  }

  Future<void> _deleteExpense(Expense expense) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Expense'),
        content: const Text('Are you sure you want to delete this expense?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await widget.storage.deleteExpense(expense.id);
      setState(() => _expenses.removeWhere((e) => e.id == expense.id));
      _showSuccessSnackBar('Expense deleted');
    } on ExpenseStorageException {
      _showErrorSnackBar('Failed to delete expense');
    }
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccessSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  double get _totalAmount =>
      _expenses.fold(0, (sum, e) => sum + e.amount);

  Widget _buildSummaryCard() {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.account_balance_wallet, size: 36),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Expenses', style: TextStyle(fontSize: 16)),
                  Text(
                    '\$${_totalAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${_expenses.length} records',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Text('No expenses added yet', style: TextStyle(fontSize: 18)),
          SizedBox(height: 8),
          Text(
            'Tap the + button to add your first expense',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseList() {
    return ListView.builder(
      itemCount: _expenses.length,
      itemBuilder: (context, index) {
        final expense = _expenses[index];
        final hasNote = expense.note.isNotEmpty;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            leading: CircleAvatar(
              child: Text(
                expense.category.isNotEmpty
                    ? expense.category[0].toUpperCase()
                    : '?',
              ),
            ),
            title: Text(
              expense.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              hasNote
                  ? '${expense.category} • ${_dateFormat.format(expense.date)}\n${expense.note}'
                  : '${expense.category} • ${_dateFormat.format(expense.date)}',
            ),
            isThreeLine: hasNote,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '\$${expense.amount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') _editExpense(expense);
                    if (value == 'delete') _deleteExpense(expense);
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(children: [
                        Icon(Icons.edit),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ]),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(children: [
                        Icon(Icons.delete),
                        SizedBox(width: 8),
                        Text('Delete'),
                      ]),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        centerTitle: true,
      ),
      body: switch ((_isLoading, _errorMessage)) {
        (true, _) => const Center(child: CircularProgressIndicator()),
        (_, final msg?) => Center(child: Text(msg)),
        _ => Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: _buildSummaryCard(),
              ),
              Expanded(
                child: _expenses.isEmpty
                    ? _buildEmptyState()
                    : _buildExpenseList(),
              ),
            ],
          ),
      },
      floatingActionButton: FloatingActionButton(
        onPressed: _addExpense,
        child: const Icon(Icons.add),
      ),
    );
  }
}