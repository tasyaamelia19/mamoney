import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/app_colors.dart';

class AddExpenseScreen extends StatelessWidget {
  const AddExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final titleCtr = TextEditingController();
    final amountCtr = TextEditingController();

    return Container(
      padding: const EdgeInsets.all(25),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("Add Expenses", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          TextField(controller: titleCtr, decoration: const InputDecoration(labelText: "Note")),
          TextField(controller: amountCtr, decoration: const InputDecoration(labelText: "Amount"), keyboardType: TextInputType.number),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () async {
              final user = Supabase.instance.client.auth.currentUser;
              await Supabase.instance.client.from('transactions').insert({
                'title': titleCtr.text,
                'amount': double.parse(amountCtr.text),
                'category': 'General',
                'type': 'expense',
                'user_id': user!.id,
              });
              Navigator.pop(context);
            },
            child: Container(
              height: 50, width: double.infinity,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), gradient: AppColors.primaryGradient),
              child: const Center(child: Text("SAVE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
            ),
          )
        ],
      ),
    );
  }
}