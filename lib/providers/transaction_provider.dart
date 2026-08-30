import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/transaction.dart';

class TransactionProvider with ChangeNotifier {
  List<Transaction> _transactions = [];
  bool _isLoading = false;

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;

  double get totalReceipts => _transactions
      .where((t) => t.isReceipt)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalPayments => _transactions
      .where((t) => t.isPayment)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get netBalance => totalReceipts - totalPayments;

  Future<void> loadTransactions() async {
    _isLoading = true;
    notifyListeners();

    try {
      _transactions = await DatabaseHelper.instance.getAllTransactions();
    } catch (e) {
      debugPrint('Error loading transactions: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadTransactionsByPerson(int personId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _transactions = await DatabaseHelper.instance.getTransactionsByPerson(personId);
    } catch (e) {
      debugPrint('Error loading transactions: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadTransactionsByDateRange(DateTime start, DateTime end) async {
    _isLoading = true;
    notifyListeners();

    try {
      _transactions = await DatabaseHelper.instance.getTransactionsByDateRange(start, end);
    } catch (e) {
      debugPrint('Error loading transactions: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTransaction(Transaction transaction) async {
    try {
      final id = await DatabaseHelper.instance.insertTransaction(transaction);
      _transactions.insert(0, transaction.copyWith(id: id));
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding transaction: $e');
    }
  }

  Future<void> deleteTransaction(Transaction transaction) async {
    try {
      await DatabaseHelper.instance.deleteTransaction(transaction);
      _transactions.removeWhere((t) => t.id == transaction.id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting transaction: $e');
    }
  }
}
