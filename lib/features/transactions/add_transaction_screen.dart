import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/models/transaction.dart' show TxType, kDefaultCategories;
import '../../core/providers.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  TxType _type = TxType.expense;
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String _category = kDefaultCategories[TxType.expense]!.first;
  DateTime _date = DateTime.now();

  void _refreshCategory() {
    final cats = kDefaultCategories[_type]!;
    if (!cats.contains(_category)) _category = cats.first;
  }

  @override
  Widget build(BuildContext context) {
    final cats = kDefaultCategories[_type]!;
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Transaksi')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            SegmentedButton<TxType>(
              segments: const [
                ButtonSegment(value: TxType.expense, label: Text('Keluar')),
                ButtonSegment(value: TxType.income, label: Text('Masuk')),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() {
                _type = s.first;
                _refreshCategory();
              }),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Jumlah (RM)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _category,
              items: cats
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
              decoration: const InputDecoration(
                  labelText: 'Kategori', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tarikh'),
              subtitle: Text(DateFormat('dd MMM yyyy').format(_date)),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now().add(const Duration(days: 1)),
                );
                if (picked != null) setState(() => _date = picked);
              },
            ),
            TextField(
              controller: _note,
              decoration: const InputDecoration(
                  labelText: 'Nota (pilihan)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () async {
                final amt = double.tryParse(_amount.text);
                if (amt == null || amt <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Isi jumlah yang sah')));
                  return;
                }
                await ref.read(transactionsProvider.notifier).add(Transaction(
                      type: _type,
                      amount: amt,
                      category: _category,
                      date: _date,
                      note: _note.text.isEmpty ? null : _note.text,
                    ));
                if (mounted) Navigator.pop(context);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
