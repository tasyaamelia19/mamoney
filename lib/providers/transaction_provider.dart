import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/transaction.dart';

final transactionProvider = riverpod.StreamProvider<List<Transaction>>((ref) {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return Stream.value([]);

return Supabase.instance.client
    .from('transactions')
    .stream(primaryKey: ['id']) 
    .eq('user_id', user.id)    // Filter diletakkan SETELAH stream
    .order('date', ascending: false) 
    .map((data) => data.map((json) => Transaction.fromJson(json)).toList());
});

final balanceProvider = riverpod.Provider<double>((ref) {
  final transactions = ref.watch(transactionProvider).maybeWhen(
    data: (data) => data,
    orElse: () => [],
  );

  double balance = 0;
  for (var t in transactions) {
    balance += t.isIncome ? t.amount : -t.amount;
  }
  return balance;
});

final transactionServiceProvider = riverpod.Provider((ref) => TransactionService());

class TransactionService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<String?> addTransaction(Transaction transaction) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return 'User not logged in';

      await _supabase.from('transactions').insert({
        ...transaction.toJson(),
        'user_id': user.id,
      });
      return null;
    } catch (e) {
      print('Add transaction error: $e');
      return 'Failed to add transaction: $e';
    }
  }

  Future<String?> updateTransaction(int id, Transaction updatedTransaction) async {
    try {
      await _supabase
          .from('transactions')
          .update(updatedTransaction.toJson())
          .eq('id', id);
      return null;
    } catch (e) {
      print('Update transaction error: $e');
      return 'Failed to update transaction: $e';
    }
  }

  Future<String?> deleteTransaction(int id) async {  // Method baru untuk delete
    try {
      await _supabase
          .from('transactions')
          .delete()
          .eq('id', id);
      return null;
    } catch (e) {
      print('Delete transaction error: $e');
      return 'Failed to delete transaction: $e';
    }
  }
}