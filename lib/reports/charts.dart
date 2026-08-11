// File path: lib/reports/charts.dart
//
// Charts = pie chart (perbelanjaan mengikut kategori) + bar chart
// (aliran 6 bulan). Guna fl_chart. Data datang dari senarai transaksi.

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/transaction.dart';

/// Pie chart: pecahan perbelanjaan ikut kategori.
/// Kembalikan Widget + legend di bawah.
class CategoryPieChart extends StatelessWidget {
  final List<ExpenseTransaction> txs;
  final String currency;

  const CategoryPieChart(
      {super.key, required this.txs, required this.currency});

  @override
  Widget build(BuildContext context) {
    // Kumpul jumlah ikut kategori.
    final Map<String, double> totals = {};
    for (final t in txs) {
      totals[t.category] = (totals[t.category] ?? 0) + t.amount;
    }
    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold(0.0, (s, e) => s + e.value);

    if (entries.isEmpty) {
      return const Center(
          child: Text('Tiada data untuk papar chart.',
              style: TextStyle(color: Colors.grey)));
    }

    final colors = [
      Colors.teal,
      Colors.orange,
      Colors.purple,
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.amber,
      Colors.indigo,
    ];

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              sections: entries.asMap().entries.map((e) {
                final i = e.key;
                final entry = e.value;
                final pct = total > 0 ? (entry.value / total * 100) : 0.0;
                return PieChartSectionData(
                  color: colors[i % colors.length],
                  value: entry.value,
                  title: '${pct.toStringAsFixed(0)}%',
                  radius: 70,
                  titleStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                );
              }).toList(),
              sectionsSpace: 2,
              centerSpaceRadius: 30,
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Legend
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: entries.asMap().entries.map((e) {
            final color = colors[e.key % colors.length];
            final entry = e.value;
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                    width: 10, height: 10, color: color),
                const SizedBox(width: 4),
                Text(entry.key,
                    style: const TextStyle(fontSize: 12)),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}

/// Bar chart: aliran perbelanjaan 6 bulan lepas.
class MonthlyTrendChart extends StatelessWidget {
  final List<ExpenseTransaction> txs;

  const MonthlyTrendChart({super.key, required this.txs});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    // 6 baris: bulan semasa + 5 lepas.
    final months = List.generate(6, (i) {
      final d = DateTime(now.year, now.month - (5 - i), 1);
      return d;
    });

    final totals = months.map((m) {
      final sum = txs.where((t) {
        final d = DateTime.fromMillisecondsSinceEpoch(t.dateMillis);
        return d.year == m.year && d.month == m.month;
      }).fold(0.0, (s, t) => s + t.amount);
      return sum;
    }).toList();

    final maxVal = totals.fold(0.0, (s, v) => v > s ? v : s);
    final monthLabels = ['Jan', 'Feb', 'Mac', 'Apr', 'Mei', 'Jun', 'Jul',
      'Ogs', 'Sep', 'Okt', 'Nov', 'Dis'];

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          maxY: maxVal > 0 ? maxVal * 1.2 : 1,
          barGroups: months.asMap().entries.map((e) {
            return BarChartGroupData(
              x: e.key,
              barRods: [
                BarChartRodData(
                  toY: totals[e.key],
                  color: Colors.teal,
                  width: 18,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            );
          }).toList(),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) {
                  final i = v.toInt();
                  if (i < 0 || i >= months.length) {
                    return const Text('');
                  }
                  return Text(monthLabels[months[i].month - 1],
                      style: const TextStyle(fontSize: 10));
                },
              ),
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }
}
