import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';
import 'modern_modal.dart';
import '../providers/transaction_provider.dart';

class TransactionCard extends StatelessWidget {
  final MpepeTransaction transaction;

  const TransactionCard({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: 'KES ', decimalDigits: 2);
    final dateFormat = DateFormat('MMM d, h:mm a');

    // Choose icon based on category/type
    IconData icon;
    Color color;
    
    if (transaction.type == TransactionType.received) {
      icon = Icons.arrow_downward;
      color = Colors.green;
    } else {
      icon = Icons.arrow_upward;
      color = AppTheme.textSecondary;
      
      switch (transaction.category) {
        case 'Utilities': 
          icon = Icons.lightbulb_outline; 
          color = Colors.orange; 
          break;
        case 'Groceries': 
          icon = Icons.shopping_cart_outlined; 
          color = Colors.blue; 
          break;
        case 'Transport': 
          icon = Icons.directions_car_outlined; 
          color = Colors.purple; 
          break;
        case 'Entertainment': 
          icon = Icons.movie_outlined; 
          color = Colors.pink; 
          break;
        case 'Withdrawal': 
          icon = Icons.money; 
          color = Colors.brown; 
          break;
        default: 
          icon = Icons.receipt_long;
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            offset: const Offset(0, 4),
            blurRadius: 12,
          )
        ],
      ),
      child: ListTile(
        onTap: () => _showTransactionDetails(context),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(
          transaction.recipient,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            dateFormat.format(transaction.date),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${transaction.isExpense ? "-" : "+"} ${currencyFormat.format(transaction.amount)}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: transaction.isExpense ? Colors.red[400] : Colors.green[600],
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              transaction.category,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  void _showTransactionDetails(BuildContext context) {
    ModernModal.show(
      context,
      title: "Details",
      child: Builder(
        builder: (context) {
          return SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: (transaction.isExpense ? Colors.red : Colors.green).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          transaction.isExpense ? Icons.arrow_upward : Icons.arrow_downward,
                          color: transaction.isExpense ? Colors.red : Colors.green,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        NumberFormat.currency(symbol: 'KES ').format(transaction.amount),
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 32),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            transaction.recipient,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey[600]),
                            textAlign: TextAlign.center,
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit, size: 16),
                            onPressed: () => _editContactName(context),
                            color: AppTheme.primaryGreen,
                          )
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                const Divider(),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Category", style: TextStyle(color: Colors.grey[600])),
                      Row(
                        children: [
                          Text(transaction.category, style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => _editCategory(context),
                            child: Icon(Icons.edit, size: 16, color: AppTheme.primaryGreen),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                _buildDetailRow(context, "Date", DateFormat('MMM d, yyyy').format(transaction.date)),
                if (transaction.note.isNotEmpty)
                  _buildDetailRow(context, "Note", transaction.note),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _addNote(context),
                    icon: const Icon(Icons.note_add),
                    label: Text(transaction.note.isEmpty ? "Add Note" : "Edit Note"),
                  ),
                ),
                const SizedBox(height: 24),
                Text("Original Message", style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Text(
                    transaction.originalMessage,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _editContactName(BuildContext context) {
    TextEditingController controller = TextEditingController(text: transaction.recipient);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Rename Contact"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: "Name (e.g. John Doe, Family)"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                await Provider.of<TransactionProvider>(context, listen: false)
                    .updateContactName(transaction, newName);
                
                Navigator.pop(ctx);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Contact Renamed")),
                );
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _addNote(BuildContext context) {
    TextEditingController controller = TextEditingController(text: transaction.note);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Add Note"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: "Note (e.g. Rent, Lunch)"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              final newNote = controller.text.trim();
              transaction.note = newNote;
              await Provider.of<TransactionProvider>(context, listen: false)
                  .updateTransaction(transaction);
              
              Navigator.pop(ctx);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Note Saved")),
              );
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _editCategory(BuildContext context) {
    final categories = [
      'Utilities',
      'Groceries',
      'Transport',
      'Entertainment',
      'Bills',
      'Withdrawal',
      'Health',
      'Transfer',
      'General',
      'Family',
      'Trip',
      'Project'
    ];
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Change Category"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: categories.length,
            itemBuilder: (c, i) {
              final cat = categories[i];
              return ListTile(
                title: Text(cat),
                leading: Icon(
                  cat == transaction.category ? Icons.check : Icons.label_outline,
                  color: AppTheme.primaryGreen,
                ),
                onTap: () async {
                  transaction.category = cat;
                  await Provider.of<TransactionProvider>(context, listen: false)
                      .updateTransaction(transaction);
                  Navigator.pop(ctx);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Category updated to $cat")),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}