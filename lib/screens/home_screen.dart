import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mamoney/screens/add_transaction_screen,dart';
import '../providers/transaction_provider.dart';
import '../providers/auth_provider.dart';
import '../models/transaction.dart';

class HomeScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionProvider);
    final balance = ref.watch(balanceProvider);
    final authService = ref.read(authServiceProvider);
    final transactionService = ref.read(transactionServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('MaMoney'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () => authService.signOut(),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.green.shade100,
            child: Center(
              child: Text(
                'Saldo: ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ').format(balance)}',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Expanded(
            child: transactions.when(
              data: (data) => ListView.builder(
                itemCount: data.length,
                itemBuilder: (context, index) {
                  final t = data[index];
                  return Dismissible(  // Widget untuk swipe-to-delete
                    key: Key(t.id.toString()),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: EdgeInsets.only(right: 20),
                      child: Icon(Icons.delete, color: Colors.white),
                    ),
                    confirmDismiss: (direction) async {
                      return await showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: Text('Hapus Transaksi'),
                            content: Text('Apakah Anda yakin ingin menghapus transaksi ini?'),
                            actions: <Widget>[
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(false),
                                child: Text('Batal'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(true),
                                child: Text('Hapus'),
                              ),
                            ],
                          );
                        },
                      );
                    },
                    onDismissed: (direction) async {
                      final error = await transactionService.deleteTransaction(t.id);
                      if (error != null) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
                        // Jika gagal, kembalikan item (opsional)
                      } else {
                        ref.invalidate(transactionProvider);  // Refresh data
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Transaksi dihapus')));
                      }
                    },
                    child: Card(
                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        title: Text(t.title),
                        subtitle: Text('${t.category} - ${DateFormat('dd/MM/yyyy').format(t.date)}'),
                        trailing: Text(
                          '${t.isIncome ? '+' : '-'}${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ').format(t.amount)}',
                          style: TextStyle(color: t.isIncome ? Colors.green : Colors.red),
                        ),
                        onTap: () => _editTransaction(context, ref, t),
                      ),
                    ),
                  );
                },
              ),
              loading: () => Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddTransactionScreen())),
        child: Icon(Icons.add),
      ),
    );
  }

  void _editTransaction(BuildContext context, WidgetRef ref, Transaction t) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => AddTransactionScreen(transaction: t)));
  }
}