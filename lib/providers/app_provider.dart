import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/database_service.dart';
import '../models/transaction_model.dart';

final dbProvider = Provider((ref) => DatabaseService());

final transactionProvider = StreamProvider<List<TransactionModel>>((ref) {
  return ref.watch(dbProvider).transactionsStream;
});
