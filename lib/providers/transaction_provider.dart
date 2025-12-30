import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../services/database_service.dart';

class TransactionProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  final Uuid _uuid = const Uuid();

  List<GambleTransaction> _transactions = [];
  List<GambleCategory> _categories = [];
  DateTime _selectedMonth = DateTime.now();

  List<GambleTransaction> get transactions => _transactions;
  List<GambleCategory> get categories => _categories;
  DateTime get selectedMonth => _selectedMonth;

  List<GambleTransaction> get currentMonthTransactions {
    return _transactions.where((t) =>
        t.date.year == _selectedMonth.year &&
        t.date.month == _selectedMonth.month).toList();
  }

  int get totalBalance => _db.getTotalBalance();

  int get currentMonthBalance {
    return currentMonthTransactions.fold(0, (sum, t) => sum + t.amount);
  }

  int get currentMonthWins {
    return currentMonthTransactions
        .where((t) => t.amount > 0)
        .fold(0, (sum, t) => sum + t.amount);
  }

  int get currentMonthLosses {
    return currentMonthTransactions
        .where((t) => t.amount < 0)
        .fold(0, (sum, t) => sum + t.amount);
  }

  Future<void> initialize() async {
    await _db.initializeDefaultCategories();
    _loadData();
  }

  void _loadData() {
    _transactions = _db.getAllTransactions();
    _categories = _db.getAllCategories();
    _categories.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    notifyListeners();
  }

  void setSelectedMonth(DateTime month) {
    _selectedMonth = DateTime(month.year, month.month, 1);
    notifyListeners();
  }

  void previousMonth() {
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1, 1);
    notifyListeners();
  }

  void nextMonth() {
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 1);
    notifyListeners();
  }

  // Transaction operations
  Future<void> addTransaction({
    required int amount,
    required String categoryId,
    required DateTime date,
    String? memo,
  }) async {
    final transaction = GambleTransaction(
      id: _uuid.v4(),
      amount: amount,
      categoryId: categoryId,
      date: date,
      memo: memo,
    );
    await _db.addTransaction(transaction);
    _loadData();
  }

  Future<void> updateTransaction(GambleTransaction transaction) async {
    await _db.updateTransaction(transaction);
    _loadData();
  }

  Future<void> deleteTransaction(String id) async {
    await _db.deleteTransaction(id);
    _loadData();
  }

  // Category operations
  Future<void> addCategory({
    required String name,
    required int iconCode,
  }) async {
    final maxSortOrder = _categories.isEmpty
        ? 0
        : _categories.map((c) => c.sortOrder).reduce((a, b) => a > b ? a : b);
    final category = GambleCategory(
      id: _uuid.v4(),
      name: name,
      iconCode: iconCode,
      isDefault: false,
      sortOrder: maxSortOrder + 1,
    );
    await _db.addCategory(category);
    _loadData();
  }

  Future<void> updateCategory(GambleCategory category) async {
    await _db.updateCategory(category);
    _loadData();
  }

  Future<void> deleteCategory(String id) async {
    await _db.deleteCategory(id);
    _loadData();
  }

  Future<void> reorderCategories(int oldIndex, int newIndex) async {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final category = _categories.removeAt(oldIndex);
    _categories.insert(newIndex, category);

    for (int i = 0; i < _categories.length; i++) {
      _categories[i].sortOrder = i;
      await _db.updateCategory(_categories[i]);
    }
    notifyListeners();
  }

  GambleCategory? getCategoryById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  // Statistics
  Map<String, int> getCategoryBalances() {
    return _db.getCategoryBalances();
  }

  Map<int, int> getMonthlyBalances(int year) {
    final Map<int, int> balances = {};
    for (int month = 1; month <= 12; month++) {
      balances[month] = _db.getMonthlyBalance(year, month);
    }
    return balances;
  }

  Map<int, int> getDailyBalances(int year, int month) {
    return _db.getDailyBalances(year, month);
  }

  List<GambleTransaction> getTransactionsByDate(int year, int month, int day) {
    return _db.getTransactionsByDate(year, month, day);
  }
}
