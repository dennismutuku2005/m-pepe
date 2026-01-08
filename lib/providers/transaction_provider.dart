import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/database_service.dart';

class TransactionProvider extends ChangeNotifier {
  List<MpepeTransaction> _transactions = [];
  bool _isLoading = true;

  List<MpepeTransaction> get transactions => _transactions;
  bool get isLoading => _isLoading;

  double get totalSpent {
    return _transactions
        .where((t) => t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalReceived {
    return _transactions
        .where((t) => !t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  TransactionProvider() {
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    _isLoading = true;
    notifyListeners();
    
    _transactions = await DatabaseService.instance.getAllTransactions();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateTransaction(MpepeTransaction transaction) async {
    await DatabaseService.instance.updateTransaction(transaction);
    // Reload to ensure order and consistency, or just update local list
    final index = _transactions.indexWhere((t) => t.id == transaction.id);
    if (index != -1) {
      _transactions[index] = transaction;
      notifyListeners();
    } else {
      loadTransactions();
    }
  }

  Future<void> updateContactName(MpepeTransaction transaction, String newName) async {
    await DatabaseService.instance.insertContact(transaction.recipient, newName);
    // This affects all transactions with this recipient
    // For simplicity, reload all to get new contact names via the JOIN query
    await loadTransactions(); 
  }

  Future<void> refresh() async {
    await loadTransactions();
  }
}
