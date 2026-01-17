import 'package:supabase_flutter/supabase_flutter.dart';

class Transaction {
  final int id;
  final String title;
  final double amount;
  final String category;
  final bool isIncome;
  final DateTime date;

  Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.isIncome,
    required this.date,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as int,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),  // Handle decimal
      category: json['category'] as String,
      isIncome: json['is_income'] as bool,  // Boolean dari Supabase
      date: DateTime.parse(json['date'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'amount': amount,
      'category': category,
      'is_income': isIncome,
      'date': date.toIso8601String(),
    };
  }
}       