import 'package:flutter/material.dart';

enum TransactionType { sent, received, paybill, buyGoods, withdraw, unknown }

class MpepeTransaction {
  final String id;
  final double amount;
  final String recipient; // or sender
  final DateTime date;
  final TransactionType type;
  final String originalMessage;
  String category;
  String note;

  MpepeTransaction({
    required this.id,
    required this.amount,
    required this.recipient,
    required this.date,
    required this.type,
    required this.originalMessage,
    this.category = 'General',
    this.note = '',
  });

  bool get isExpense => type == TransactionType.sent || type == TransactionType.paybill || type == TransactionType.buyGoods || type == TransactionType.withdraw;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'recipient': recipient,
      'date': date.toIso8601String(),
      'type': type.index,
      'originalMessage': originalMessage,
      'category': category,
      'note': note,
    };
  }

  factory MpepeTransaction.fromMap(Map<String, dynamic> map) {
    return MpepeTransaction(
      id: map['id'],
      amount: map['amount'],
      recipient: map['recipient'],
      date: DateTime.parse(map['date']),
      type: TransactionType.values[map['type']],
      originalMessage: map['originalMessage'],
      category: map['category'],
      note: map['note'] ?? '',
    );
  }
}
