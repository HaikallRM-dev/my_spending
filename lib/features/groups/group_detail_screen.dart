import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/models/group.dart';
import '../../core/models/transaction.dart';
import '../../core/providers.dart';
import '../transactions/add_transaction_screen.dart';

class GroupDetailScreen extends ConsumerWidget {
  const GroupDetailScreen({super.key, required this.group});
  final Group group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L(ref.watch(localeProvider));
    final fmt = ref.watch(moneyFormatProvider);
    final all = ref.watch(transactionsProvider);
    final txs = all.where((e) => e.groupId == group.id).toList();
    final bills = txs.where((e) => e.isBill).toList();
    final expenses = txs.where((e) => !e.isBill).toList();

    final totalBills =
        bills.fold(0.0, (s, e) => s + e.amount);
    final totalExp =
        expenses.fold(0.0, (s, e) => s + e.amount);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(group.name),
          bottom: TabBar(
            tabs: [
              Tab(text: '${t.tr('bills')} (${bills.length})'),
              Tab(text: '${t.tr('expenses')} (${expenses.length})'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => AddTransactionScreen(groupId: group.id)),
              ),
            )
          ],
        ),
        body: Column(
          children: [
            Card(
              margin: const EdgeInsets.all(12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _Total(label: t.tr('totalBills'), value: fmt.format(totalBills), color: Colors.orange),
                    _Total(label: t.tr('totalExpenses'), value: fmt.format(totalExp), color: Colors.red),
                  ],
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _List(items: bills, ref: ref, t: t, fmt: fmt),
                  _List(items: expenses, ref: ref, t: t, fmt: fmt),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.items, required this.ref, required this.t, required this.fmt});
  final List<Transaction> items;
  final WidgetRef ref;
  final L t;
  final NumberFormat fmt;

  @override
  Widget build(BuildContext context) => items.isEmpty
      ? Center(child: Text(t.tr('noTransactions')))
      : ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, i) {
            final tx = items[i];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: tx.type == TxType.income
                    ? Colors.green.shade100
                    : Colors.red.shade100,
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
                MaterialPageRoute(
                    builder: (_) => AddTransactionScreen(edit: tx)),
              ),
            );
          },
        );
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.value, required this.color});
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
