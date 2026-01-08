import 'package:flutter_sms_inbox/flutter_sms_inbox.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/transaction_model.dart';
import 'database_service.dart';

class SmsService {
  final SmsQuery _query = SmsQuery();
  final DatabaseService _db = DatabaseService.instance;

  Future<List<MpepeTransaction>> getTransactions() async {
    // 1. Get cached transactions first
    List<MpepeTransaction> cached = await _db.getAllTransactions();
    
    // 2. Request permission and sync new SMS
    var permission = await Permission.sms.status;
    if (permission.isDenied) {
      await Permission.sms.request();
    }
    
    if (await Permission.sms.isGranted) {
      print("SMS Permission granted. Syncing...");
      await _syncMessages();
      // 3. Return updated list from DB
      return await _db.getAllTransactions();
    }
    
    return cached;
  }

  Future<void> _syncMessages() async {
    try {
      List<SmsMessage> messages = await _query.querySms(
        kinds: [SmsQueryKind.inbox],
        address: 'MPESA', 
      );
      
      List<MpepeTransaction> newTransactions = _parseMessages(messages);
      if (newTransactions.isNotEmpty) {
        await _db.batchInsert(newTransactions);
        print("Synced ${newTransactions.length} transactions");
      }
    } catch (e) {
      print("Error syncing SMS: $e");
    }
  }

  List<MpepeTransaction> _parseMessages(List<SmsMessage> messages) {
    List<MpepeTransaction> transactions = [];
    
    for (var msg in messages) {
      if (msg.body == null) continue;
      
      try {
        final body = msg.body!;
        final transaction = _parseSingleMessage(body, msg.date ?? DateTime.now());
        if (transaction != null) {
          transactions.add(transaction);
        }
      } catch (e) {
        // Skip malformed messages
      }
    }
    return transactions;
  }

  MpepeTransaction? _parseSingleMessage(String body, DateTime date) {
    // Advanced Regex Patterns
    
    // 1. Sent to Person (Standard)
    // "QB123... Confirmed. Ksh1,200.00 sent to JANE DOE 07..."
    final sentPattern = RegExp(r'([A-Z0-9]+)\s+Confirmed\.\s+Ksh([0-9,]+\.?[0-9]*)\s+sent to\s+(.+?)\s+(?:on|for)');
    
    // 2. Paybill / Buy Goods (Tills)
    // "QB123... Confirmed. Ksh100.00 sent to NAIVAS for account..."
    // "QB123... Confirmed. Ksh50.00 paid to KAFE..."
    final paybillPattern = RegExp(r'([A-Z0-9]+)\s+Confirmed\.\s+Ksh([0-9,]+\.?[0-9]*)\s+(?:sent to|paid to)\s+(.+?)(?:\s+for account.+)?\s+on');
    
    // 3. Received
    final receivedPattern = RegExp(r'([A-Z0-9]+)\s+Confirmed\.\s+You have received\s+Ksh([0-9,]+\.?[0-9]*)\s+from\s+(.+?)\s+on');

    // 4. Withdraw
    final withdrawPattern = RegExp(r'([A-Z0-9]+)\s+Confirmed\.\s+Ksh([0-9,]+\.?[0-9]*)\s+withdrawn from\s+(.+?)\s+on');
    
    // 5. Airtime
    final airtimePattern = RegExp(r'([A-Z0-9]+)\s+Confirmed\.\s+You bought Ksh([0-9,]+\.?[0-9]*)\s+of airtime\s+on');

    String? id, recipient, rawAmount;
    TransactionType type = TransactionType.unknown;
    String category = 'General';

    if (receivedPattern.hasMatch(body)) {
      final match = receivedPattern.firstMatch(body)!;
      id = match.group(1);
      rawAmount = match.group(2);
      recipient = match.group(3); // Sender
      type = TransactionType.received;
      category = 'Income';
    } else if (withdrawPattern.hasMatch(body)) {
      final match = withdrawPattern.firstMatch(body)!;
      id = match.group(1);
      rawAmount = match.group(2);
      recipient = match.group(3); // Agent
      type = TransactionType.withdraw;
      category = 'Withdrawal';
    } else if (airtimePattern.hasMatch(body)) {
      final match = airtimePattern.firstMatch(body)!;
      id = match.group(1);
      rawAmount = match.group(2);
      recipient = "Safaricom Airtime";
      type = TransactionType.sent;
      category = 'Bills';
    } else if (paybillPattern.hasMatch(body)) {
      final match = paybillPattern.firstMatch(body)!;
      id = match.group(1);
      rawAmount = match.group(2);
      recipient = match.group(3);
      type = TransactionType.paybill; // Or buyGoods
      category = _categorize(recipient!);
    } else if (sentPattern.hasMatch(body)) {
      final match = sentPattern.firstMatch(body)!;
      id = match.group(1);
      rawAmount = match.group(2);
      recipient = match.group(3);
      type = TransactionType.sent;
      category = _categorize(recipient!);
    }

    if (id != null && rawAmount != null && recipient != null) {
      // Clean recipient (remove phone numbers if mixed in sometimes)
      // recipient = recipient.replaceAll(RegExp(r'\d{10,12}'), '').trim(); 
      // User said "ask me whose this number belongs to" -> Keep number for now.

      return MpepeTransaction(
        id: id,
        amount: double.parse(rawAmount.replaceAll(',', '')),
        recipient: recipient.trim(),
        date: date,
        type: type,
        originalMessage: body,
        category: category,
      );
    }

    return null;
  }

  String _categorize(String recipient) {
    recipient = recipient.toUpperCase();
    if (recipient.contains('KPLC') || recipient.contains('KENYA POWER') || recipient.contains('TOKEN')) return 'Utilities';
    if (recipient.contains('NAIVAS') || recipient.contains('QUICKMART') || recipient.contains('CARREFOUR') || recipient.contains('SUPERMARKET') || recipient.contains('FARMERS')) return 'Groceries';
    if (recipient.contains('UBER') || recipient.contains('BOLT') || recipient.contains('SHELL') || recipient.contains('TOTAL') || recipient.contains('ENGEN')) return 'Transport';
    if (recipient.contains('AIRTEL') || recipient.contains('SAFARICOM') || recipient.contains('AIRTIME') || recipient.contains('INTERNET') || recipient.contains('ZUKU') || recipient.contains('JTL')) return 'Bills';
    if (recipient.contains('WINES') || recipient.contains('LIQUOR') || recipient.contains('PUB') || recipient.contains('RESTAURANT') || recipient.contains('HOTEL') || recipient.contains('CAFE')) return 'Entertainment';
    if (recipient.contains('HOSPITAL') || recipient.contains('CHEMIST') || recipient.contains('PHARMACY') || recipient.contains('HEALTH')) return 'Health';
    if (recipient.contains('SURA A') || recipient.contains('MPESA')) return 'Transfer'; // Often internal
    return 'General';
  }
}
