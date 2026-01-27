import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import '../core/app_colors.dart';

class StatScreen extends StatefulWidget {
  const StatScreen({super.key});

  @override
  State<StatScreen> createState() => _StatScreenState();
}

class _StatScreenState extends State<StatScreen> {
  bool isExpense = true;
  List<dynamic> transactions = [];
  bool isLoading = true;
  double totalAmount = 0;

  final Map<String, Map<String, dynamic>> categoryStyles = {
    'Food': {'icon': Icons.fastfood, 'color': Colors.orange},
    'Shopping': {'icon': Icons.shopping_bag, 'color': Colors.purple},
    'Entertainment': {'icon': Icons.movie, 'color': Colors.red},
    'Travel': {'icon': Icons.flight, 'color': Colors.teal},
    'Education': {'icon': Icons.book, 'color': Colors.blue},
    'Health': {'icon': Icons.medical_services, 'color': Colors.green},
    'Home Rent': {'icon': Icons.home, 'color': Colors.orangeAccent},
    'Pet Groom': {'icon': Icons.pets, 'color': Colors.blueAccent},
  };

  @override
  void initState() {
    super.initState();
    fetchTransactions();
  }

  Future<void> fetchTransactions() async {
    try {
      final userId = Supabase.instance.client.auth.currentUser!.id;
      final data = await Supabase.instance.client
          .from('transactions')
          .select()
          .eq('user_id', userId)
          .eq('type', isExpense ? 'expense' : 'income')
          .order('created_at', ascending: false);

      if (mounted) {
        setState(() {
          transactions = data;
          totalAmount = data.fold(0.0, (sum, item) => sum + double.parse(item['amount'].toString()));
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Fetch Error: $e");
    }
  }

  Future<void> _deleteTransaction(String id, int index) async {
    try {
      await Supabase.instance.client.from('transactions').delete().eq('id', id);
      if (mounted) {
        setState(() {
          transactions.removeAt(index);
          totalAmount = transactions.fold(0.0, (sum, item) => sum + double.parse(item['amount'].toString()));
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Berhasil dihapus"), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      debugPrint("Delete Error: $e");
    }
  }

  Future<bool?> _showDeleteConfirmDialog() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Transaksi?"),
        content: const Text("Data ini akan hilang secara permanen."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Hapus", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF0F5),
      appBar: AppBar(
        title: const Text("Transaction History", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchTransactions,
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: transactions.length + 4, // 4 adalah jumlah header widgets
                itemBuilder: (context, index) {
                  if (index == 0) return _buildTabSwitcher();
                  if (index == 1) return _buildTotalDisplay();
                  if (index == 2) return _buildChartArea();
                  if (index == 3) return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 15),
                    child: Text("Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  );

                  final txIndex = index - 4;
                  final item = transactions[txIndex];
                  final style = categoryStyles[item['category']] ?? {'icon': Icons.help, 'color': Colors.grey};

                  // --- FITUR GESER (DISMISSIBLE) ---
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Dismissible(
                      key: Key(item['id'].toString()),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (direction) => _showDeleteConfirmDialog(),
                      onDismissed: (direction) => _deleteTransaction(item['id'].toString(), txIndex),
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(20)),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      child: _buildTransactionCard(item, style, txIndex),
                    ),
                  );
                },
              ),
            ),
    );
  }

  Widget _buildTransactionCard(dynamic item, dynamic style, int index) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: style['color'].withOpacity(0.1),
            child: Icon(style['icon'], color: style['color']),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['category'], style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(DateFormat('dd MMM yyyy').format(DateTime.parse(item['created_at'])), 
                     style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "Rp ${NumberFormat('#,###').format(item['amount'])}",
                style: TextStyle(fontWeight: FontWeight.bold, color: isExpense ? Colors.red : Colors.green),
              ),
              const SizedBox(height: 5),
              // TOMBOL HAPUS (KLIK)
              GestureDetector(
                onTap: () async {
                  bool? confirm = await _showDeleteConfirmDialog();
                  if (confirm == true) _deleteTransaction(item['id'].toString(), index);
                },
                child: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabSwitcher() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          Expanded(child: _buildTabButton("Income", !isExpense)),
          Expanded(child: _buildTabButton("Expenses", isExpense)),
        ],
      ),
    );
  }

  Widget _buildTabButton(String label, bool active) {
    return GestureDetector(
      onTap: () {
        setState(() { isExpense = label == "Expenses"; isLoading = true; });
        fetchTransactions();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          gradient: active ? AppColors.bgAuthGradient : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(label, style: TextStyle(color: active ? Colors.white : Colors.grey, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildTotalDisplay() {
    return Column(
      children: [
        Text("Total ${isExpense ? 'Expenses' : 'Income'}", style: const TextStyle(color: Colors.grey)),
        Text("Rp ${NumberFormat('#,###').format(totalAmount)}", 
             style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF3E4685))),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildChartArea() {
    if (transactions.isEmpty) return const SizedBox(height: 150, child: Center(child: Text("No data for chart")));
    return SizedBox(
      height: 150,
      child: BarChart(
        BarChartData(
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          barGroups: transactions.asMap().entries.map((e) {
            return BarChartGroupData(x: e.key, barRods: [
              BarChartRodData(toY: double.parse(e.value['amount'].toString()), gradient: AppColors.bgAuthGradient, width: 12)
            ]);
          }).toList(),
        ),
      ),
    );
  }
}