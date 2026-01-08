import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../theme/app_theme.dart';
import 'activity_screen.dart';
import '../providers/transaction_provider.dart';

class GroupsScreen extends StatelessWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        final transactions = provider.transactions;
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator()); // Or shimmer
        }

        // Calculate totals
        double totalSpent = 0;
        Map<String, double> categorySpending = {};

        for (var t in transactions) {
          if (t.isExpense) {
            totalSpent += t.amount;
            categorySpending[t.category] = (categorySpending[t.category] ?? 0) + t.amount;
          }
        }

        // Sort categories by spend desc
        var sortedEntries = categorySpending.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        
        final currencyFormat = NumberFormat.currency(symbol: 'KES ', decimalDigits: 0);
        final textColor = Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(
            title: Text('Spending Groups', style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            centerTitle: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              IconButton(onPressed: () {}, icon: Icon(Icons.sort, color: textColor)),
            ],
          ),
          body: totalSpent == 0 
          ? Center(child: Text("No expenses yet", style: TextStyle(color: Colors.grey[600]))) 
          : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [AppTheme.primaryGreen, AppTheme.darkGreen]),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryGreen.withOpacity(0.3),
                        offset: const Offset(0, 10),
                        blurRadius: 20
                      )
                    ]
                  ),
                  child: Column(
                    children: [
                       const Text(
                        'Total Spent this Month', 
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currencyFormat.format(totalSpent),
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  "Breakdown by Category",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                
                ListView.separated(
                  itemCount: sortedEntries.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  separatorBuilder: (c, i) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final entry = sortedEntries[index];
                    return _buildFromCategory(context, entry.key, entry.value, totalSpent, currencyFormat);
                  },
                ),
                 // Extra padding for bottom nav
                 const SizedBox(height: 80),
              ],
            ),
          ),
          endDrawer: Drawer(
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.horizontal(left: Radius.circular(30))),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   const SizedBox(height: 40),
                   Text("Create Group", style: Theme.of(context).textTheme.headlineMedium),
                   // ... (Rest of drawer same)
                   // Truncating for brevity in this replace block, need to be careful not to delete existing drawer
                   const SizedBox(height: 24),
                   const TextField(
                     decoration: InputDecoration(
                       labelText: "Group Name",
                       hintText: "e.g. Family, Trip",
                       border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                     ),
                   ),
                   const SizedBox(height: 16),
                   const TextField(
                     keyboardType: TextInputType.number,
                     decoration: InputDecoration(
                       labelText: "Monthly Budget",
                       prefixText: "KES ",
                       border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                     ),
                   ),
                   const SizedBox(height: 32),
                   SizedBox(
                     width: double.infinity,
                     height: 50,
                     child: ElevatedButton(
                       onPressed: () {
                         Navigator.pop(context);
                         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Group Created (Mock)")));
                       }, 
                       style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen, foregroundColor: Colors.white),
                       child: const Text("Create Group")
                     ),
                   ),
                ],
              ),
            ),
          ),
          floatingActionButton: Builder(
            builder: (context) {
              return FloatingActionButton(
                onPressed: () {
                  Scaffold.of(context).openEndDrawer();
                },
                backgroundColor: AppTheme.primaryGreen,
                child: const Icon(Icons.add, color: Colors.white),
              );
            }
          ),
        );
      },
    );
  }

  Widget _buildFromCategory(BuildContext context, String category, double amount, double total, NumberFormat fmt) {
    IconData icon;
    Color color;

    switch (category) {
      case 'Utilities': icon = Icons.lightbulb_outline; color = Colors.orange; break;
      case 'Groceries': icon = Icons.shopping_cart_outlined; color = Colors.blue; break;
      case 'Transport': icon = Icons.directions_car_outlined; color = Colors.purple; break;
      case 'Entertainment': icon = Icons.movie_outlined; color = Colors.pink; break;
      case 'Bills': icon = Icons.receipt_long; color = Colors.indigo; break;
      case 'Withdrawal': icon = Icons.money; color = Colors.brown; break;
      case 'Health': icon = Icons.local_hospital; color = Colors.red; break;
      default: icon = Icons.category; color = Colors.teal;
    }

    return _buildGroupCard(
      context,
      icon: icon,
      iconColor: color,
      title: category,
      spent: amount,
      budget: 0, // No budget yet
      color: color,
      total: total,
      fmt: fmt,
    );
  }

  Widget _buildGroupCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required double spent,
    required double budget,
    required Color color,
    required double total,
    required NumberFormat fmt,
  }) {
    final percentage = (spent / total).clamp(0.0, 1.0);
    final percentString = (percentage * 100).toStringAsFixed(1);

    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => ActivityScreen(categoryFilter: title)));
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              offset: const Offset(0, 4),
              blurRadius: 10,
            )
          ],
        ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: iconColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: iconColor),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(
                        fmt.format(spent), 
                        style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('$percentString%', style: TextStyle(fontWeight: FontWeight.bold, color: color)),
                  const Text('of total', style: TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 6,
              backgroundColor: color.withOpacity(0.1),
              color: color,
            ),
          ),
        ],
      ),
      ),
    );
  }
}
