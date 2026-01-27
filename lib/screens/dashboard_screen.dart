import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart'; 
import '../providers/app_provider.dart';
import '../models/transaction_model.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String selectedPeriod = "Bulanan";
  String userName = "Tasya"; // Data profil dinamis

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF4A90E2), size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Halo, $userName!", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        actions: [
          GestureDetector(
            onTap: () => _showEditProfileDialog(),
            child: const CircleAvatar(radius: 16, child: Icon(Icons.person, size: 20)),
          ),
          IconButton(
            onPressed: () => _showSnackBar("Belum ada notifikasi baru"),
            icon: const Icon(Icons.notifications, color: Color(0xFF4A90E2)),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: transactionsAsync.when(
        data: (transactions) => SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              _buildWalletCard(transactions),
              const SizedBox(height: 25),
              const Text("Transaksi Terbaru", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              _buildTransactionGrid(), 
              const SizedBox(height: 25),
              _buildStatisticsSection(transactions),
              const SizedBox(height: 20),
              const Text("Riwayat Transaksi", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              _buildRiwayatList(transactions),
              const SizedBox(height: 100),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text("Database Error: $e")),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF4A90E2),
        onPressed: () => _showAddTransactionForm(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: const Icon(Icons.remove, color: Colors.white),
      ),
    );
  }

  void _showEditProfileDialog() {
    final nameController = TextEditingController(text: userName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Profil"),
        content: TextField(controller: nameController, decoration: const InputDecoration(labelText: "Nama Lengkap")),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(onPressed: () {
            setState(() => userName = nameController.text);
            Navigator.pop(context);
          }, child: const Text("Simpan")),
        ],
      ),
    );
  }

  void _showSnackBar(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Widget _buildWalletCard(List<TransactionModel> data) {
    double income = data.where((t) => t.type == 'income').fold(0, (p, e) => p + e.amount);
    double expense = data.where((t) => t.type == 'expense').fold(0, (p, e) => p + e.amount);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF4A90E2), Color(0xFF357ABD)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text("Wallet Card", style: TextStyle(color: Colors.white70, fontSize: 12)),
            IconButton(
              padding: EdgeInsets.zero, constraints: const BoxConstraints(),
              icon: const Icon(Icons.help_outline, color: Colors.white, size: 20),
              onPressed: () => _showSnackBar("Total saldo dari Pemasukan - Pengeluaran"),
            ),
          ]),
          Text("Rp ${NumberFormat("#,###").format(12500000 + income - expense)}", style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _cardInfo(Icons.arrow_upward, "Pemasukan", "Rp ${NumberFormat("#,###").format(income)}"),
            _cardInfo(Icons.arrow_downward, "Pengeluaran", "Rp ${NumberFormat("#,###").format(expense)}"),
          ])
        ],
      ),
    );
  }

  Widget _cardInfo(IconData icon, String label, String val) {
    return Row(children: [
      Icon(icon, color: Colors.white70, size: 14),
      const SizedBox(width: 5),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
        Text(val, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
      ]),
    ]);
  }

  Widget _buildTransactionGrid() {
    final items = [
      {'n': 'Belanja Bulanan', 'i': Icons.directions_car, 'c': Colors.blue},
      {'n': 'Makan & Minum', 'i': Icons.restaurant, 'c': Colors.green},
      {'n': 'Transport', 'i': Icons.train, 'c': Colors.red},
      {'n': 'Lainnya', 'i': Icons.grid_view, 'c': Colors.orange},
    ];
    return GridView.builder(
      shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 2.8, crossAxisSpacing: 10, mainAxisSpacing: 10),
      itemCount: 4,
      itemBuilder: (context, i) => InkWell(
        onTap: () => _showAddTransactionForm(context, initialCat: items[i]['n'] as String),
        child: Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
          child: Row(children: [
            const SizedBox(width: 10),
            Icon(items[i]['i'] as IconData, color: items[i]['c'] as Color, size: 20),
            const SizedBox(width: 10),
            Text(items[i]['n'] as String, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          ]),
        ),
      ),
    );
  }

  Widget _buildStatisticsSection(List<TransactionModel> transactions) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ["Mingguan", "Bulanan", "Tahunan"].map((p) => GestureDetector(
              onTap: () => setState(() => selectedPeriod = p),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                decoration: BoxDecoration(color: selectedPeriod == p ? const Color(0xFF4A90E2) : Colors.transparent, borderRadius: BorderRadius.circular(20)),
                child: Text(p, style: TextStyle(color: selectedPeriod == p ? Colors.white : Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            )).toList(),
          ),
          const SizedBox(height: 25),
          SizedBox(
            height: 150,
            child: Row(
              children: [
                Expanded(child: LineChart(_lineChartData(transactions))),
                SizedBox(width: 100, child: PieChart(PieChartData(sections: _pieChartSections(transactions)))),
              ],
            ),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(12)),
            child: const Text("Grafik bulan ini 10% Saldo Anda telah diperbarui secara otomatis!", textAlign: TextAlign.center, style: TextStyle(color: Colors.green, fontSize: 10)),
          )
        ],
      ),
    );
  }

  Widget _buildRiwayatList(List<TransactionModel> transactions) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      itemBuilder: (context, i) {
        final item = transactions[i];
        return Dismissible(
          key: Key(item.id.toString()), 
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: Colors.red.shade400,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (direction) async {
            try {
              await ref.read(dbProvider).deleteTransaction(item.id); 
              ref.invalidate(transactionProvider);
              _showSnackBar("Transaksi berhasil dihapus");
            } catch (e) {
              _showSnackBar("Gagal menghapus: RLS Error atau Koneksi");
              ref.invalidate(transactionProvider);
            }
          },
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: const Color(0xFFF5F9FF),
              child: Icon(
                item.type == 'income' ? Icons.arrow_upward : Icons.payment,
                size: 18,
                color: Colors.blue,
              ),
            ),
            title: Text(item.category, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            // MENAMPILKAN CATATAN DI SUBTITLE
            subtitle: Text(
              "${item.type == 'income' ? 'Pemasukan' : 'Pengeluaran'}${item.note != null && item.note!.isNotEmpty ? ' • ${item.note}' : ''}", 
              style: const TextStyle(fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Text(
              "${item.type == 'income' ? '+' : '-'} Rp ${NumberFormat("#,###").format(item.amount)}",
              style: TextStyle(
                color: item.type == 'income' ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAddTransactionForm(BuildContext context, {String? initialCat}) {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    DateTime selectedDate = DateTime.now();
    String currentType = 'expense';
    String currentCat = initialCat ?? 'Belanja';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final expenseCats = [
            {'l': 'Belanja', 'i': Icons.shopping_bag, 'c': Colors.green},
            {'l': 'Makanan', 'i': Icons.restaurant, 'c': Colors.red},
            {'l': 'Listrik', 'i': Icons.lightbulb_outline, 'c': Colors.orange},
            {'l': 'Transportasi', 'i': Icons.train, 'c': Colors.purple},
          ];
          final incomeCats = [
            {'l': 'Gaji', 'i': Icons.monetization_on, 'c': Colors.blue},
            {'l': 'Usaha', 'i': Icons.store, 'c': Colors.teal},
            {'l': 'Bonus', 'i': Icons.card_giftcard, 'c': Colors.pink},
            {'l': 'Hibah', 'i': Icons.volunteer_activism, 'c': Colors.indigo},
          ];
          final activeCats = currentType == 'expense' ? expenseCats : incomeCats;

          return Container(
            decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom + 20, top: 20, left: 25, right: 25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(children: [
                  _typeButton("Pengeluaran", currentType == 'expense', () => setModalState(() { currentType = 'expense'; currentCat = 'Belanja'; })),
                  const SizedBox(width: 10),
                  _typeButton("Pemasukan", currentType == 'income', () => setModalState(() { currentType = 'income'; currentCat = 'Gaji'; })),
                  const Spacer(),
                  const Icon(Icons.link, color: Colors.grey, size: 20),
                ]),
                const SizedBox(height: 25),
                TextField(
                  controller: amountController,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  decoration: const InputDecoration(hintText: "Rp 0", border: InputBorder.none),
                ),
                const SizedBox(height: 20),
                Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: activeCats.map((cat) => 
                  _catIcon(cat['i'] as IconData, cat['l'] as String, cat['c'] as Color, currentCat == cat['l'], () => setModalState(() => currentCat = cat['l'] as String))
                ).toList()),
                const SizedBox(height: 25),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(color: const Color(0xFFF5F9FF), borderRadius: BorderRadius.circular(25)),
                  child: TextField(
                    controller: noteController,
                    decoration: const InputDecoration(icon: Icon(Icons.check_box_outline_blank, size: 18, color: Colors.grey), hintText: "Catatan (Opsional)", border: InputBorder.none, hintStyle: TextStyle(fontSize: 13)),
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(context: context, initialDate: selectedDate, firstDate: DateTime(2000), lastDate: DateTime(2100));
                    if (picked != null) setModalState(() => selectedDate = picked);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                    decoration: BoxDecoration(color: const Color(0xFFF5F9FF), borderRadius: BorderRadius.circular(25)),
                    child: Row(children: [
                      const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
                      const SizedBox(width: 10),
                      Text(DateFormat('dd/MM/yyyy').format(selectedDate), style: const TextStyle(fontSize: 13)),
                    ]),
                  ),
                ),
                const SizedBox(height: 30),
               ElevatedButton(
                  onPressed: () async {
                    final val = double.tryParse(amountController.text) ?? 0;
                    final note = noteController.text;
                    if (val > 0) {
                      try {
                        // Memanggil fungsi dengan 4 parameter
                        await ref.read(dbProvider).addTransaction(val, currentCat, currentType, note);
                        ref.invalidate(transactionProvider); 
                        if (context.mounted) Navigator.pop(context);
                      } catch (e) {
                        _showSnackBar("Gagal menyimpan: Pastikan kolom 'note' ada di database");
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF76C87C), minimumSize: const Size(double.infinity, 55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), elevation: 0),
                  child: const Text("Simpan Transaksi", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _typeButton(String label, bool isSelected, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(color: isSelected ? const Color(0xFF4A90E2) : Colors.white, borderRadius: BorderRadius.circular(20), border: isSelected ? null : Border.all(color: Colors.grey.shade300)),
      child: Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
    ),
  );

  Widget _catIcon(IconData i, String l, Color c, bool s, VoidCallback t) => GestureDetector(
    onTap: t,
    child: Column(children: [
      Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: c.withOpacity(s ? 0.2 : 0.05), borderRadius: BorderRadius.circular(15), border: s ? Border.all(color: c) : null), child: Icon(i, color: c, size: 24)),
      const SizedBox(height: 8),
      Text(l, style: const TextStyle(fontSize: 10, color: Colors.grey)),
    ]),
  );

  LineChartData _lineChartData(List<TransactionModel> transactions) {
    final spots = transactions.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.amount / 10000)).toList();
    return LineChartData(gridData: const FlGridData(show: false), titlesData: const FlTitlesData(show: false), borderData: FlBorderData(show: false), lineBarsData: [LineChartBarData(spots: spots.isEmpty ? [const FlSpot(0,0)] : spots, isCurved: true, color: Colors.blue, barWidth: 3, dotData: const FlDotData(show: true))]);
  }

  List<PieChartSectionData> _pieChartSections(List<TransactionModel> transactions) {
    return [
      PieChartSectionData(color: Colors.purple.shade300, value: 60, radius: 18, showTitle: false),
      PieChartSectionData(color: Colors.green.shade400, value: 40, radius: 18, showTitle: false),
    ];
  }
}