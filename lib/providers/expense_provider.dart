import 'package:flutter/foundation.dart';
import '../models/expense.dart';
import '../database/database_helper.dart';

class ExpenseProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  List<Expense> _expenses = [];
  bool _isLoading = false;

  List<Expense> get expenses => _expenses;
  bool get isLoading => _isLoading;

  // Get total amount spent
  double get totalSpent {
    return _expenses.fold(0.0, (sum, expense) => sum + expense.amount);
  }

  // Get expenses grouped by category
  Map<String, double> get categoryTotals {
    final Map<String, double> totals = {};
    for (var expense in _expenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0.0) + expense.amount;
    }
    return totals;
  }

  // Get expenses for current month
  List<Expense> get currentMonthExpenses {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    return _expenses.where((expense) {
      return expense.date.isAfter(firstDayOfMonth) &&
          expense.date.isBefore(lastDayOfMonth);
    }).toList();
  }

  // Get total spent in current month
  double get currentMonthTotal {
    return currentMonthExpenses.fold(
        0.0, (sum, expense) => sum + expense.amount);
  }

  // Load all expenses
  Future<void> loadExpenses() async {
    _isLoading = true;
    notifyListeners();

    try {
      _expenses = await _dbHelper.getAllExpenses();
    } catch (e) {
      debugPrint('Error loading expenses: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add new expense
  Future<void> addExpense(Expense expense) async {
    try {
      final newExpense = await _dbHelper.createExpense(expense);
      _expenses.insert(0, newExpense);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding expense: $e');
      rethrow;
    }
  }

  // Update existing expense
  Future<void> updateExpense(Expense expense) async {
    try {
      await _dbHelper.updateExpense(expense);
      final index = _expenses.indexWhere((e) => e.id == expense.id);
      if (index != -1) {
        _expenses[index] = expense;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating expense: $e');
      rethrow;
    }
  }

  // Delete expense
  Future<void> deleteExpense(int id) async {
    try {
      await _dbHelper.deleteExpense(id);
      _expenses.removeWhere((expense) => expense.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting expense: $e');
      rethrow;
    }
  }

  // Get expenses by category
  Future<List<Expense>> getExpensesByCategory(String category) async {
    return _expenses.where((expense) => expense.category == category).toList();
  }

  // Get expenses by date range
  Future<List<Expense>> getExpensesByDateRange(
      DateTime start, DateTime end) async {
    return _expenses.where((expense) {
      return expense.date.isAfter(start) && expense.date.isBefore(end);
    }).toList();
  }

  // Clear all expenses (use with caution)
  Future<void> clearAllExpenses() async {
    try {
      await _dbHelper.deleteAllExpenses();
      _expenses.clear();
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing expenses: $e');
      rethrow;
    }
  }
}
