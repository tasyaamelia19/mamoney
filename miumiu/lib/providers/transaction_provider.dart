import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/transaction_model.dart';

final supabase = Supabase.instance.client;

final transactionStreamProvider = StreamProvider<List<TransactionModel>>((ref) {
  return supabase
      .from('transactions')
      .stream(primaryKey: ['id'])
      .order('created_at')
      .map((data) => data.map((json) => TransactionModel.fromMap(json)).toList());
});