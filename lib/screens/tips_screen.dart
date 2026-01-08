import 'package:flutter/material.dart';

class TipsScreen extends StatelessWidget {
  const TipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("Daily Tips")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildTipCard(
            "Save on Transaction Fees",
            "Try to group your withdrawals. Withdrawing KES 2,000 once is cheaper than KES 1,000 twice.",
            Colors.orange
          ),
          _buildTipCard(
             "Utility Token",
             "Buy tokens in bulk at the beginning of the month to avoid running out during peak hours.",
             Colors.blue
          ),
          _buildTipCard(
            "Emergency Fund",
            "Aim to save at least 10% of your M-Pesa income into a savings account or M-Shwari Lock Savings.",
            Colors.green
          ),
        ],
      ),
    );
  }

  Widget _buildTipCard(String title, String content, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color.withAlpha(200))),
          const SizedBox(height: 8),
          Text(content, style: const TextStyle(fontSize: 16, height: 1.5)),
        ],
      ),
    );
  }
}
