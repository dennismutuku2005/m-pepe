import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../theme/app_theme.dart';
import 'activity_screen.dart';
import '../providers/transaction_provider.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        final transactions = provider.transactions;
        if (transactions.isEmpty && !provider.isLoading) {
          return Scaffold(
             backgroundColor: Theme.of(context).scaffoldBackgroundColor,
             appBar: AppBar(title: const Text('Analytics'), backgroundColor: Colors.transparent, elevation: 0),
             body: Center(child: Text("No data to analyze", style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black))),
          );
        }

        final textColor = Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(
            title: Text('Analytics', style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            centerTitle: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Weekly Spending", style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: textColor, fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 20),
                _buildWeeklyChart(context, transactions),
                const SizedBox(height: 30),
                Text("Category Breakdown", style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: textColor, fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 20),
                 _buildCategoryList(context, transactions),
                 const SizedBox(height: 80),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWeeklyChart(BuildContext context, List<MpepeTransaction> transactions) {
    // Process data: Group last 7 days
    Map<int, double> weekData = {};
    DateTime now = DateTime.now();
    double weekTotal = 0;
    
    for (int i = 6; i >= 0; i--) {
      weekData[i] = 0; // Initialize
    }

    for (var t in transactions) {
      if (!t.isExpense) continue;
      final diff = now.difference(t.date).inDays;
      if (diff >= 0 && diff < 7) {
        weekData[6 - diff] = (weekData[6 - diff] ?? 0) + t.amount;
        weekTotal += t.amount;
      }
    }

    List<FlSpot> spots = [];
    weekData.forEach((key, value) {
      spots.add(FlSpot(key.toDouble(), value));
    });

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
           BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8)),
        ]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   const Text("Weekly Trend", style: TextStyle(color: Colors.grey, fontSize: 14)),
                   const SizedBox(height: 4),
                   Text(
                     "Total KES ${NumberFormat.compact().format(weekTotal)}", 
                     style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)
                   ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(20)),
                child: const Text("+5.2%", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 30),
          AspectRatio(
            aspectRatio: 1.70,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final date = DateTime.now().subtract(Duration(days: 6 - value.toInt()));
                        return Padding(
                          padding: const EdgeInsets.only(top: 12.0),
                          child: Text(
                            DateFormat('E').format(date).substring(0, 3),
                            style: TextStyle(fontSize: 12, color: Colors.grey[400], fontWeight: FontWeight.bold),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: 6,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    curveSmoothness: 0.35,
                    color: AppTheme.primaryGreen,
                    barWidth: 5,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                         return FlDotCirclePainter(
                           radius: 6,
                           color: Colors.white,
                           strokeWidth: 3,
                           strokeColor: AppTheme.primaryGreen,
                         );
                      }
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppTheme.primaryGreen.withOpacity(0.3),
                          AppTheme.primaryGreen.withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryList(BuildContext context, List<MpepeTransaction> transactions) {
    Map<String, double> categories = {};
    double total = 0;

    for (var t in transactions) {
      if (t.isExpense) {
        categories[t.category] = (categories[t.category] ?? 0) + t.amount;
        total += t.amount;
      }
    }

    var sortedEntries = categories.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      children: sortedEntries.map((e) {
        final percentage = total > 0 ? (e.value / total) : 0.0;
        return GestureDetector(
          onTap: () {
             Navigator.push(context, MaterialPageRoute(builder: (_) => ActivityScreen(categoryFilter: e.key)));
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.05),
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
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _getColor(e.key).withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(_getIcon(e.key), color: _getColor(e.key), size: 20),
                        ),
                        const SizedBox(width: 12),
                        Text(e.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Text(
                      NumberFormat.currency(symbol: 'KES ').format(e.value),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: percentage,
                    backgroundColor: _getColor(e.key).withOpacity(0.1),
                    color: _getColor(e.key),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Color _getColor(String category) {
    switch (category) {
      case 'Utilities': return Colors.orange;
      case 'Groceries': return Colors.blue;
      case 'Transport': return Colors.purple;
      case 'Entertainment': return Colors.pink;
      case 'Withdrawal': return Colors.brown;
      default: return AppTheme.primaryGreen;
    }
  }

  IconData _getIcon(String category) {
    switch (category) {
      case 'Utilities': return Icons.lightbulb;
      case 'Groceries': return Icons.shopping_cart;
      case 'Transport': return Icons.directions_car;
      case 'Entertainment': return Icons.movie;
      case 'Withdrawal': return Icons.money;
      default: return Icons.receipt;
    }
  }
}
