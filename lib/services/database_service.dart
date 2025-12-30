import 'package:hive/hive.dart';
import '../models/category.dart';
import '../models/transaction.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Box<GambleCategory> get categoryBox => Hive.box<GambleCategory>('categories');
  Box<GambleTransaction> get transactionBox => Hive.box<GambleTransaction>('transactions');

  // Category operations
  Future<void> initializeDefaultCategories() async {
    if (categoryBox.isEmpty) {
      final defaultCategories = GambleCategory.getDefaultCategories();
      for (var category in defaultCategories) {
        await categoryBox.put(category.id, category);
      }
    } else {
      // マイグレーション: 既存カテゴリにsortOrderを設定
      int index = 0;
      for (var category in categoryBox.values) {
        if (category.sortOrder == 0 && index > 0) {
          category.sortOrder = index;
          await categoryBox.put(category.id, category);
        }
        index++;
      }
    }
  }

  List<GambleCategory> getAllCategories() {
    return categoryBox.values.toList();
  }

  GambleCategory? getCategory(String id) {
    return categoryBox.get(id);
  }

  Future<void> addCategory(GambleCategory category) async {
    await categoryBox.put(category.id, category);
  }

  Future<void> updateCategory(GambleCategory category) async {
    await categoryBox.put(category.id, category);
  }

  Future<void> deleteCategory(String id) async {
    await categoryBox.delete(id);
  }

  // Transaction operations
  List<GambleTransaction> getAllTransactions() {
    final transactions = transactionBox.values.toList();
    transactions.sort((a, b) => b.date.compareTo(a.date));
    return transactions;
  }

  List<GambleTransaction> getTransactionsByMonth(int year, int month) {
    return transactionBox.values.where((t) {
      return t.date.year == year && t.date.month == month;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  List<GambleTransaction> getTransactionsByCategory(String categoryId) {
    return transactionBox.values.where((t) => t.categoryId == categoryId).toList();
  }

  Future<void> addTransaction(GambleTransaction transaction) async {
    await transactionBox.put(transaction.id, transaction);
  }

  Future<void> updateTransaction(GambleTransaction transaction) async {
    await transactionBox.put(transaction.id, transaction);
  }

  Future<void> deleteTransaction(String id) async {
    await transactionBox.delete(id);
  }

  // Statistics
  int getTotalBalance() {
    return transactionBox.values.fold(0, (sum, t) => sum + t.amount);
  }

  int getMonthlyBalance(int year, int month) {
    return getTransactionsByMonth(year, month).fold(0, (sum, t) => sum + t.amount);
  }

  Map<String, int> getCategoryBalances() {
    final Map<String, int> balances = {};
    for (var transaction in transactionBox.values) {
      balances[transaction.categoryId] =
          (balances[transaction.categoryId] ?? 0) + transaction.amount;
    }
    return balances;
  }

  Map<int, int> getDailyBalances(int year, int month) {
    final Map<int, int> balances = {};
    final transactions = getTransactionsByMonth(year, month);
    for (var t in transactions) {
      balances[t.date.day] = (balances[t.date.day] ?? 0) + t.amount;
    }
    return balances;
  }

  List<GambleTransaction> getTransactionsByDate(int year, int month, int day) {
    return transactionBox.values.where((t) {
      return t.date.year == year && t.date.month == month && t.date.day == day;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }
}
