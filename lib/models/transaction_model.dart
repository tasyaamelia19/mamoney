class TransactionModel {
  final String id;
  final double amount;
  final String category;
  final String type;
  final DateTime createdAt;
  final String? note;

  TransactionModel({
    required this.id,
    required this.amount,
    required this.category,
    required this.type,
    required this.createdAt,
    this.note,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] ?? 'Lainnya',
      type: map['type'] ?? 'expense',
      createdAt: DateTime.parse(map['created_at']),
      note: map['note'],
    );
  }
}