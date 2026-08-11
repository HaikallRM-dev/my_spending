import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/models/transaction.dart';
import '../../core/providers.dart';
import '../transactions/add_transaction_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txs = ref.watch(transactionsProvider);
    final currency = NumberFormat.currency(locale: 'ms_MY', symbol: 'RM');

    final income = txs
        .where((t) => t.type == TxType.income)
        .fold(0.0, (s, t) => s + t.amount);
    final expense = txs
        .where((t) => t.type == TxType.expense)
        .fold(0.0, (s, t) => s + t.amount);
    final balance = income - expense;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Spending'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const SettingsScreen())),
          )
        ],
      ),
      body: Column(
        children: [
          _SummaryCard(
              balance: balance, income: income, expense: expense, fmt: currency),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Transaksi terkini',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          Expanded(
            child: txs.isEmpty
                ? const Center(
                    child: Text('Tiada transaksi lagi.\nTekan + untuk tambah.',
                        textAlign: TextAlign.center))
                : ListView.builder(
                    itemCount: txs.length,
                    itemBuilder: (_, i) {
                      final t = txs[i];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: t.type == TxType.income
                              ? Colors.green.shade100
                              : Colors.red.shade100,
                          child: Icon(
                            t.type == TxType.income
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            color: t.type == TxType.income
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                        title: Text(t.category),
                        subtitle: Text(
                            '${DateFormat('dd MMM yyyy').format(t.date)}${t.note != null ? ' • ${t.note}' : ''}'),
                        trailing: Text(
                          '${t.type == TxType.income ? '+' : '-'}${currency.format(t.amount)}',
                          style: TextStyle(
                            color: t.type == TxType.income
                                ? Colors.green
                                : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onLongPress: () => ref
                            .read(transactionsProvider.notifier)
                            .delete(t.id),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTransactionScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard(
      {required this.balance,
      required this.income,
      required this.expense,
      required this.fmt});
  final double balance;
  final double income;
  final double expense;
  final NumberFormat fmt;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('Baki', style: TextStyle(color: Colors.grey)),
            Text(fmt.format(balance),
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _Mini(label: 'Masuk', value: fmt.format(income), color: Colors.green),
                _Mini(label: 'Keluar', value: fmt.format(expense), color: Colors.red),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Mini extends StatelessWidget {
  const _Mini(
      {required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value,
              style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        ],
      );
}
