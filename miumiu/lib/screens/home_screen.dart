import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

import '../providers/profile_provider.dart';
import 'add_transaction_screen.dart';
import 'stat_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  double totalBalance = 0;
  double totalIncome = 0;
  double totalExpense = 0;
  List<dynamic> transactions = [];
  bool isLoading = true;

  int selectedIndex = 0; // 0 = Home, 1 = Grafik

  @override
  void initState() {
    super.initState();
    refreshData();
  }

  Future<void> refreshData() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;

      final data = await Supabase.instance.client
          .from('transactions')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      double income = 0;
      double expense = 0;

      for (var item in data) {
        final amount = double.tryParse(item['amount'].toString()) ?? 0;
        if (item['type'] == 'income') {
          income += amount;
        } else {
          expense += amount;
        }
      }

      if (mounted) {
        setState(() {
          transactions = data;
          totalIncome = income;
          totalExpense = expense;
          totalBalance = income - expense;
          isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Map<String, dynamic> _getCategoryStyle(String category) {
    final c = category.toLowerCase();
    if (c.contains('food')) return {'icon': Icons.fastfood, 'color': Colors.orange};
    if (c.contains('shop')) return {'icon': Icons.shopping_bag, 'color': Colors.purple};
    if (c.contains('travel')) return {'icon': Icons.flight, 'color': Colors.teal};
    if (c.contains('health')) return {'icon': Icons.medical_services, 'color': Colors.green};
    if (c.contains('edu')) return {'icon': Icons.book, 'color': Colors.blue};
    return {'icon': Icons.category, 'color': Colors.blueGrey};
  }

  @override
  Widget build(BuildContext context) {
    final profileName = ref.watch(profileProvider);
    final currency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF0F5),

      // ================= BODY =================
      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,
          children: [
            _homeContent(currency, profileName),
            const StatScreen(),
          ],
        ),
      ),

      // ================= FAB ADD =================
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
          ).then((_) => refreshData());
        },
        shape: const CircleBorder(),
        elevation: 4,
        child: Container(
          width: 60,
          height: 60,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [Color(0xFFFF4B91), Color(0xFF9131FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Icon(Icons.add, color: Colors.white, size: 36),
        ),
      ),

      // ================= BOTTOM BAR =================
      bottomNavigationBar: BottomAppBar(
        height: 65,
        color: Colors.white,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // HOME
            IconButton(
              icon: Icon(
                Icons.home_rounded,
                size: 30,
                color: selectedIndex == 0 ? Colors.purple : Colors.grey,
              ),
              onPressed: () {
                setState(() => selectedIndex = 0);
                refreshData();
              },
            ),

            const SizedBox(width: 56), // ruang FAB

            // GRAFIK
            IconButton(
              icon: Icon(
                Icons.bar_chart_rounded,
                size: 30,
                color: selectedIndex == 1 ? Colors.purple : Colors.grey,
              ),
              onPressed: () {
                setState(() => selectedIndex = 1);
              },
            ),
          ],
        ),
      ),
    );
  }

  // ================= HOME CONTENT =================
  Widget _homeContent(NumberFormat currency, AsyncValue<String> profileName) {
    return RefreshIndicator(
      onRefresh: refreshData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(profileName),
            const SizedBox(height: 25),
            _buildBalanceCard(currency),
            const SizedBox(height: 30),
            const Text(
              "Recent Transactions",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : transactions.isEmpty
                    ? const Center(child: Text("Belum ada transaksi"))
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: transactions.length,
                        itemBuilder: (context, index) =>
                            _buildTransactionItem(transactions[index]),
                      ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  // ================= WIDGET =================
  Widget _buildHeader(AsyncValue<String> profileName) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const CircleAvatar(
              backgroundColor: Colors.orangeAccent,
              child: Icon(Icons.person, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Welcome back!",
                    style: TextStyle(color: Colors.purple, fontSize: 12)),
                profileName.when(
                  data: (name) => Text(name,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  loading: () => const Text("..."),
                  error: (_, __) => const Text("User"),
                ),
              ],
            ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.settings, color: Colors.grey),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBalanceCard(NumberFormat currency) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: const LinearGradient(
          colors: [Color(0xFF00B4DB), Color(0xFFE01E5A)],
        ),
      ),
      child: Column(
        children: [
          const Text("Total Balance", style: TextStyle(color: Colors.white70)),
          Text(
            currency.format(totalBalance),
            style: const TextStyle(
                fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _miniStat("Income", currency.format(totalIncome), Colors.greenAccent),
              _miniStat("Expense", currency.format(totalExpense), Colors.orangeAccent),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String amount, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
        Text(amount,
            style: TextStyle(color: color, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildTransactionItem(dynamic item) {
    final isExpense = item['type'] == 'expense';
    final style = _getCategoryStyle(item['category'] ?? '');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: style['color'].withOpacity(0.1),
            child: Icon(style['icon'], color: style['color']),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['category'] ?? 'Other',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(item['created_at'].toString().split('T')[0],
                    style:
                        const TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
          ),
          Text(
            "${isExpense ? '-' : '+'} Rp ${item['amount']}",
            style: TextStyle(
                color: isExpense ? Colors.red : Colors.green,
                fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
