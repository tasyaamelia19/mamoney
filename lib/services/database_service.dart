import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/transaction_model.dart';

class DatabaseService {
  final _client = Supabase.instance.client;

  // Login resmi
  Future<bool> signIn(String email, String password) async {
    try {
      final response = await _client.auth.signInWithPassword(email: email, password: password);
      return response.user != null;
    } catch (e) {
      return false;
    }
  }

  // Daftar user baru
  Future<void> signUp(String email, String password) async {
    await _client.auth.signUp(email: email, password: password);
  }

  // PERBAIKAN: Gunakan dynamic agar tidak error tipe data saat hapus
  Future<void> deleteTransaction(dynamic id) async {
    await _client.from('transactions').delete().eq('id', id);
  }

  // Stream data real-time untuk Grafik dan List
  Stream<List<TransactionModel>> get transactionsStream {
    return _client
        .from('transactions')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => TransactionModel.fromMap(json)).toList());
  }

  // Fungsi simpan transaksi (Sekarang sudah menerima parameter note)
  Future<void> addTransaction(double amount, String category, String type, String note) async {
    final user = _client.auth.currentUser;
    await _client.from('transactions').insert({
      'amount': amount,
      'category': category,
      'type': type,
      'note': note, // Pastikan kolom 'note' ada di tabel transactions Supabase
      if (user != null) 'user_id': user.id,
    });
  }
}