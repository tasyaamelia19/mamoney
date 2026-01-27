class TransactionModel {
  final String id;
  final String title;
  final double amount;
  final String category; // SIMPAN KEY: food, shopping, dll
  final String type;

  TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.type,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      title: map['title'] ?? '',
      amount: (map['amount'] as num).toDouble(),
      category: map['category'], 
      type: map['type'] ?? 'expense',
    );
  }
}