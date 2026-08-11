import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/models/transaction.dart';
import '../../core/utils/money.dart';

/// Pie chart perbelanjaan mengikut kategori.
class CategoryPieChart extends StatelessWidget {
  const CategoryPieChart(
      {super.key, required this.expenses, required this.currencyCode});
  final List<Transaction> expenses;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    if (expenses.isEmpty) {
      return const Center(child: Text('Tiada data'));
    }
    final totals = <String, double>{};
    for (final t in expenses) {
      totals[t.category] = (totals[t.category] ?? 0) + t.amount;
    }
    final total = totals.values.fold(0.0, (a, b) => a + b);
    final colors = [
      Colors.teal,
      Colors.orange,
      Colors.purple,
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.amber,
      Colors.indigo,
      Colors.pink,
    ];
    var i = 0;
    final sections = totals.entries.map((e) {
      final c = colors[i % colors.length];
      i++;
      return PieChartSectionData(
        value: e.value,
        title: '${e.key}\n${moneyFormatter(currencyCode).format(e.value)}',
        radius: 90,
        titleStyle: const TextStyle(fontSize: 10, color: Colors.white),
        color: c,
      );
    }).toList();

    final legend = totals.entries.map((e) {
      final idx = totals.keys.toList().indexOf(e.key);
      final c = colors[idx % colors.length];
      final pct = total > 0 ? (e.value / total * 100).toStringAsFixed(0) : '0';
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Container(width: 12, height: 12, color: c),
            const SizedBox(width: 6),
            Expanded(child: Text(e.key)),
            Text('$pct%  ${moneyFormatter(currencyCode).format(e.value)}'),
          ],
        ),
      );
    }).toList();

    return Row(
      children: [
        SizedBox(
          width: 170,
          height: 170,
          child: PieChart(PieChartData(
            sections: sections,
            sectionsSpace: 2,
            centerSpaceRadius: 30,
          )),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(children: legend)),
      ],
    );
  }
}

/// Bar chart aliran perbelanjaan 6 bulan lepas.
class TrendBarChart extends StatelessWidget {
  const TrendBarChart(
      {super.key, required this.transactions, required this.currencyCode});
  final List<Transaction> transactions;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final months = List.generate(6, (i) {
      final d = DateTime(now.year, now.month - (5 - i), 1);
      return d;
    });
    final totals = months.map((m) {
      return transactions
          .where((t) =>
              t.type == TxType.expense &&
              t.date.year == m.year &&
              t.date.month == m.month)
          .fold(0.0, (a, b) => a + b.amount);
    }).toList();

    final maxY = totals.fold(0.0, (a, b) => a > b ? a : b);
    final bars = totals.asMap().entries.map((e) {
      return BarChartGroupData(
        x: e.key,
        barRods: [
          BarChartRodData(
            toY: e.value,
            color: Colors.teal,
            width: 16,
            borderRadius: BorderRadius.circular(4),
          )
        ],
      );
    }).toList();

    return SizedBox(
      height: 180,
      child: BarChart(BarChartData(
        maxY: maxY * 1.2,
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final idx = v.toInt();
                if (idx < 0 || idx >= months.length) return const Text('');
                return Text(DateFormat('MMM').format(months[idx]));
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        barGroups: bars,
      )),
    );
  }
}
