import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/models/transaction.dart';
import '../../core/providers.dart';
import '../reports/charts.dart';
import '../transactions/add_transaction_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    _month = DateTime(DateTime.now().year, DateTime.now().month);
  }

  List<Transaction> _filtered(List<Transaction> all) => all
      .where((t) => t.date.year == _month.year && t.date.month == _month.month)
      .where((t) => t.groupId == null)
      .toList();

  @override
  Widget build(BuildContext context) {
    final t = L(ref.watch(localeProvider));
    final all = ref.watch(transactionsProvider);
    final fmt = ref.watch(moneyFormatProvider);
    final list = _filtered(all);

    final income = list
        .where((e) => e.type == TxType.income)
        .fold(0.0, (s, e) => s + e.amount);
    final expense = list
        .where((e) => e.type == TxType.expense)
        .fold(0.0, (s, e) => s + e.amount);
    final balance = income - expense;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.tr('appName')),
        actions: [
          _MonthPicker(
            month: _month,
            onChanged: (m) => setState(() => _month = m),
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _SummaryCard(balance: balance, income: income, expense: expense, fmt: fmt, t: t),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.tr('byCategory'),
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  CategoryPieChart(
                    expenses:
                        list.where((e) => e.type == TxType.expense).toList(),
                    currencyCode: ref.watch(currencyProvider),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.tr('trend'),
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TrendBarChart(
                    transactions: all.where((e) => e.groupId == null).toList(),
                    currencyCode: ref.watch(currencyProvider),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(t.tr('expense'),
              style: const TextStyle(fontWeight: FontWeight.bold)),
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('—'),
            )
          else
            ...list.map((tx) => _TxTile(tx: tx, ref: ref, t: t)).toList(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const AddTransactionScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _TxTile extends StatelessWidget {
  const _TxTile({required this.tx, required this.ref, required this.t});
  final Transaction tx;
  final WidgetRef ref;
  final L t;

  @override
  Widget build(BuildContext context) {
    final fmt = ref.watch(moneyFormatProvider);
    return ListTile(
      leading: CircleAvatar(
        backgroundColor:
            tx.type == TxType.income ? Colors.green.shade100 : Colors.red.shade100,
        child: Icon(
          tx.type == TxType.income ? Icons.arrow_downward : Icons.arrow_upward,
          color: tx.type == TxType.income ? Colors.green : Colors.red,
        ),
      ),
      title: Text(tx.category),
      subtitle: Text(
          '${DateFormat('dd MMM').format(tx.date)}${tx.note != null ? ' • ${tx.note}' : ''}'),
      trailing: Text(
        '${tx.type == TxType.income ? '+' : '-'}${fmt.format(tx.amount)}',
        style: TextStyle(
          color: tx.type == TxType.income ? Colors.green : Colors.red,
          fontWeight: FontWeight.bold,
        ),
      ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AddTransactionScreen(edit: tx)),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard(
      {required this.balance,
      required this.income,
      required this.expense,
      required this.fmt,
      required this.t});
  final double balance;
  final double income;
  final double expense;
  final NumberFormat fmt;
  final L t;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(t.tr('balance'), style: const TextStyle(color: Colors.grey)),
              Text(fmt.format(balance),
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _Mini(label: t.tr('income'), value: fmt.format(income), color: Colors.green),
                  _Mini(label: t.tr('expense'), value: fmt.format(expense), color: Colors.red),
                ],
              ),
            ],
          ),
        ),
      );
}

class _Mini extends StatelessWidget {
  const _Mini({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        ],
      );
}

class _MonthPicker extends StatelessWidget {
  const _MonthPicker({required this.month, required this.onChanged});
  final DateTime month;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) => IconButton(
        icon: Text(DateFormat('MMM yyyy').format(month)),
        onPressed: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: month,
            firstDate: DateTime(2020),
            lastDate: DateTime.now(),
            initialEntryMode: DatePickerEntryMode.calendarOnly,
          );
          if (picked != null) {
            onChanged(DateTime(picked.year, picked.month));
          }
        },
      );
}
