import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/app_colors.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  bool isIncome = false;
  final TextEditingController amountController = TextEditingController();

  DateTime selectedDate = DateTime.now();

  // ⬇️ SIMPAN KEY BUKAN LABEL
  String selectedCategory = 'food';

  // ⬇️ KEY (DATABASE) + LABEL (UI)
  final List<Map<String, dynamic>> categories = [
    {'key': 'food', 'label': 'Food', 'icon': Icons.fastfood, 'color': Colors.orange},
    {'key': 'shopping', 'label': 'Shopping', 'icon': Icons.shopping_bag, 'color': Colors.purple},
    {'key': 'entertainment', 'label': 'Entertainment', 'icon': Icons.movie, 'color': Colors.red},
    {'key': 'travel', 'label': 'Travel', 'icon': Icons.flight, 'color': Colors.teal},
    {'key': 'education', 'label': 'Education', 'icon': Icons.book, 'color': Colors.blue},
    {'key': 'health', 'label': 'Health', 'icon': Icons.medical_services, 'color': Colors.green},
    {'key': 'home', 'label': 'Home Rent', 'icon': Icons.home, 'color': Colors.orangeAccent},
  ];

  Future<void> saveTransaction() async {
    if (amountController.text.isEmpty) return;

    await Supabase.instance.client.from('transactions').insert({
      'amount': double.parse(amountController.text),
      'category': selectedCategory, // ⬅️ PASTI key kecil
      'type': isIncome ? 'income' : 'expense',
      'created_at': selectedDate.toIso8601String(),
      'title': selectedCategory,
    });

    if (mounted) Navigator.pop(context);
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Transaction")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Income / Expense
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => setState(() => isIncome = true),
                    child: const Text("Income"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => setState(() => isIncome = false),
                    child: const Text("Expense"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Amount
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(prefixText: "Rp "),
            ),
            const SizedBox(height: 20),

            // Category
            DropdownButton<String>(
              value: selectedCategory,
              isExpanded: true,
              items: categories.map((cat) {
                return DropdownMenuItem<String>(
                  value: cat['key'],
                  child: Row(
                    children: [
                      Icon(cat['icon'], color: cat['color']),
                      const SizedBox(width: 10),
                      Text(cat['label']),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (val) => setState(() => selectedCategory = val!),
            ),
            const SizedBox(height: 20),

            // Date
            ListTile(
              onTap: _selectDate,
              leading: const Icon(Icons.calendar_today),
              title: Text(DateFormat('dd MMM yyyy').format(selectedDate)),
            ),

            const Spacer(),

            ElevatedButton(
              onPressed: saveTransaction,
              child: const Text("SAVE"),
            ),
          ],
        ),
      ),
    );
  }
}