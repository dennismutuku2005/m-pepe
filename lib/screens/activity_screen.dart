import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../services/database_service.dart';
import '../models/transaction_model.dart';
import '../theme/app_theme.dart';
import '../widgets/transaction_card.dart';
import '../widgets/skeleton_transaction_card.dart';
import '../providers/transaction_provider.dart';

class ActivityScreen extends StatefulWidget {
  final String? initialFilter; // Income, Expense
  final String? categoryFilter; // Utilities, Groceries, etc.

  const ActivityScreen({super.key, this.initialFilter, this.categoryFilter});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  String _filter = 'All'; 
  String? _categoryFilter;

  @override
  void initState() {
    super.initState();
    if (widget.initialFilter != null) {
      _filter = widget.initialFilter!;
    }
    if (widget.categoryFilter != null) {
      _categoryFilter = widget.categoryFilter;
    }
    // Data is loaded by Provider on init
  }

  // Helper to get transactions from provider
  List<MpepeTransaction> _getFilteredTransactions(List<MpepeTransaction> allTx) {
    List<MpepeTransaction> list = allTx;
    
    // Apply Main Filter
    if (_filter == 'Income') list = list.where((t) => !t.isExpense).toList();
    if (_filter == 'Expense') list = list.where((t) => t.isExpense).toList();
    
    // Apply Category Filter
    if (_categoryFilter != null) {
      list = list.where((t) => t.category == _categoryFilter).toList();
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(_categoryFilter != null ? '$_categoryFilter History' : 'My Activity', style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(icon: Icon(Icons.search, color: textColor), onPressed: () {}),
        ],
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, provider, child) {
          final filteredTransactions = _getFilteredTransactions(provider.transactions);
          
          return Column(
            children: [
              _buildFilterTabs(),
              const SizedBox(height: 10),
              Expanded(
                child: provider.isLoading 
                ? _buildShimmerList()
                : filteredTransactions.isEmpty 
                  ? Center(child: Text("No transactions found", style: TextStyle(color: Colors.grey[600])))
                  : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: filteredTransactions.length,
                  itemBuilder: (context, index) {
                    final tx = filteredTransactions[index];
                    
                    bool showHeader = false;
                    if (index == 0) {
                      showHeader = true;
                    } else {
                      final prev = filteredTransactions[index - 1];
                      if (!_isSameDay(tx.date, prev.date)) showHeader = true;
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showHeader) 
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            child: Text(
                              _getDateLabel(tx.date),
                              style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        TransactionCard(transaction: tx),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
  
  Widget _buildShimmerList() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: 6,
      itemBuilder: (context, index) {
        return const SkeletonTransactionCard();
      },
    );
  }

  Widget _buildFilterTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: ['All', 'Income', 'Expense', 'Date'].map((f) {
          final isSelected = _filter == f;
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ChoiceChip(
              label: Text(f), 
              selected: isSelected,
              onSelected: (val) => setState(() => _filter = f),
              selectedColor: const Color(0xFF00C805),
              labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
              backgroundColor: Colors.white,
              side: BorderSide.none,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          );
        }).toList(),
      ),
    );
  }


  String _getDateLabel(DateTime date) {
    if (_isSameDay(date, DateTime.now())) return 'TODAY';
    if (_isSameDay(date, DateTime.now().subtract(const Duration(days: 1)))) return 'YESTERDAY';
    return DateFormat('MMM d, yyyy').format(date).toUpperCase();
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
