import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';

class StatisticsScreen extends StatefulWidget {
  final List<Transaction> transactions;
  const StatisticsScreen({super.key, required this.transactions});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  }

  List<Transaction> get _monthlyTransactions =>
      widget.transactions.where((t) =>
          t.date.year == _selectedMonth.year && t.date.month == _selectedMonth.month).toList();

  double get _totalIncome => _monthlyTransactions
      .where((t) => t.type == TransactionType.income)
      .fold<double>(0, (s, t) => s + t.amount);

  double get _totalExpense => _monthlyTransactions
      .where((t) => t.type == TransactionType.expense)
      .fold<double>(0, (s, t) => s + t.amount);

  Map<String, double> _categorySums() {
    final map = <String, double>{};
    for (final t in _monthlyTransactions.where((t) => t.type == TransactionType.expense)) {
      map[t.category.name] = (map[t.category.name] ?? 0) + t.amount;
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '¥', decimalDigits: 2);
    final catSums = _categorySums();
    final maxCat = catSums.values.isEmpty ? 1.0 : catSums.values.reduce((a, b) => a > b ? a : b);

    return Scaffold(
      appBar: AppBar(title: const Text('月度统计')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => setState(() => _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1)),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    DateFormat('yyyy年MM月').format(_selectedMonth),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    final next = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
                    if (!next.isAfter(DateTime.now())) {
                      setState(() => _selectedMonth = next);
                    }
                  },
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _InfoCard('收入', currencyFormat.format(_totalIncome), Colors.green),
                    _InfoCard('支出', currencyFormat.format(_totalExpense), Colors.red),
                    _InfoCard('结余', currencyFormat.format(_totalIncome - _totalExpense),
                        _totalIncome >= _totalExpense ? Colors.blue : Colors.orange),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (catSums.isNotEmpty) ...[
              const Text('支出分类排行', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ...(() {
                final sorted = catSums.entries.toList()
                  ..sort((a, b) => b.value.compareTo(a.value));
                return sorted.map((e) => _CategoryBar(
                      name: e.key,
                      amount: e.value,
                      maxAmount: maxCat,
                      total: _totalExpense,
                      currencyFormat: currencyFormat,
                      categories: defaultCategories,
                    ));
              })(),
            ] else
              const Center(child: Text('本月暂无记录')),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _InfoCard(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _CategoryBar extends StatelessWidget {
  final String name;
  final double amount;
  final double maxAmount;
  final double total;
  final NumberFormat currencyFormat;
  final List<Category> categories;

  const _CategoryBar({
    required this.name,
    required this.amount,
    required this.maxAmount,
    required this.total,
    required this.currencyFormat,
    required this.categories,
  });

  @override
  Widget build(BuildContext context) {
    final cat = categories.firstWhere((c) => c.name == name, orElse: () => defaultCategories.last);
    final color = Color(cat.color);
    final pct = total > 0 ? (amount / total * 100).toStringAsFixed(1) : '0';
    final barWidth = maxAmount > 0 ? (amount / maxAmount).clamp(0.05, 1.0) : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.circle, size: 12, color: color),
          const SizedBox(width: 8),
          SizedBox(width: 50, child: Text(name, style: const TextStyle(fontSize: 14))),
          const SizedBox(width: 8),
          Expanded(
            child: Stack(
              children: [
                Container(height: 20, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10))),
                FractionallySizedBox(
                  widthFactor: barWidth,
                  child: Container(height: 20, decoration: BoxDecoration(color: color.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(10))),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 100,
            child: Text('${currencyFormat.format(amount)} ($pct%)',
                textAlign: TextAlign.right, style: const TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
