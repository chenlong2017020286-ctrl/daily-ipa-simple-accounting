import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../services/storage_service.dart';
import 'add_transaction_screen.dart';
import 'statistics_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Transaction> _transactions = [];
  double _balance = 0;
  final _currencyFormat = NumberFormat.currency(symbol: '¥', decimalDigits: 2);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final ts = await StorageService.loadTransactions();
    final bal = await StorageService.getBalance();
    if (mounted) {
      setState(() {
        _transactions = ts;
        _balance = bal;
      });
    }
  }

  Color _typeColor(TransactionType type) =>
      type == TransactionType.income ? Colors.green : Colors.red;

  Future<void> _deleteTransaction(String id) async {
    final t = _transactions.firstWhere((e) => e.id == id);
    final delta = t.type == TransactionType.income ? -t.amount : t.amount;
    await StorageService.deleteTransaction(id);
    await StorageService.updateBalance(delta);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<Transaction>>{};
    for (final t in _transactions) {
      final key = DateFormat('yyyy-MM-dd').format(t.date);
      grouped.putIfAbsent(key, () => []).add(t);
    }
    final income = _transactions
        .where((t) => t.type == TransactionType.income)
        .fold<double>(0, (s, t) => s + t.amount);
    final expense = _transactions
        .where((t) => t.type == TransactionType.expense)
        .fold<double>(0, (s, t) => s + t.amount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('极简记账'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                ],
              ),
            ),
            child: Column(
              children: [
                const Text('当前余额', style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 8),
                Text(
                  _currencyFormat.format(_balance),
                  style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _SummaryItem('收入', _currencyFormat.format(income), Colors.greenAccent),
                    _SummaryItem('支出', _currencyFormat.format(expense), Colors.redAccent),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _transactions.isEmpty
                ? const Center(child: Text('暂无记录，点击右下角添加'))
                : ListView.builder(
                    itemCount: grouped.length,
                    itemBuilder: (context, index) {
                      final date = grouped.keys.elementAt(index);
                      final items = grouped[date]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                            child: Text(
                              _formatDateHeader(date),
                              style: const TextStyle(color: Colors.grey, fontSize: 13),
                            ),
                          ),
                          ...items.map((t) => Dismissible(
                                key: Key(t.id),
                                direction: DismissDirection.endToStart,
                                onDismissed: (_) => _deleteTransaction(t.id),
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  color: Colors.red,
                                  child: const Icon(Icons.delete, color: Colors.white),
                                ),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Color(t.category.color).withValues(alpha: 0.2),
                                    child: Icon(
                                      _iconForCategory(t.category.icon),
                                      color: Color(t.category.color),
                                      size: 22,
                                    ),
                                  ),
                                  title: Text(t.category.name),
                                  subtitle: t.note.isNotEmpty ? Text(t.note, maxLines: 1, overflow: TextOverflow.ellipsis) : null,
                                  trailing: Text(
                                    '${t.type == TransactionType.income ? '+' : '-'}${_currencyFormat.format(t.amount)}',
                                    style: TextStyle(
                                      color: _typeColor(t.type),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              )),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTransactionScreen())).then((_) => _loadData()),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => StatisticsScreen(transactions: _transactions)));
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: '账单'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: '统计'),
        ],
      ),
    );
  }

  String _formatDateHeader(String dateStr) {
    final d = DateTime.parse(dateStr);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(d.year, d.month, d.day);
    if (target == today) return '今天';
    if (target == today.subtract(const Duration(days: 1))) return '昨天';
    return DateFormat('MM月dd日 EEEE', 'zh').format(d);
  }

  IconData _iconForCategory(String icon) {
    switch (icon) {
      case 'restaurant': return Icons.restaurant;
      case 'directions_car': return Icons.directions_car;
      case 'shopping_bag': return Icons.shopping_bag;
      case 'home': return Icons.home;
      case 'sports_esports': return Icons.sports_esports;
      case 'local_hospital': return Icons.local_hospital;
      case 'school': return Icons.school;
      default: return Icons.more_horiz;
    }
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String amount;
  final Color color;
  const _SummaryItem(this.label, this.amount, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
        const SizedBox(height: 4),
        Text(amount, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
