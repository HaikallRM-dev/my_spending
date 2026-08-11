import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/models/group.dart';
import '../../core/models/transaction.dart';
import '../../core/providers.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key, this.edit, this.groupId});

  /// Jika edit, isi dengan transaksi sedia ada.
  final Transaction? edit;

  /// Jika tidak null, mod terus masuk ke kumpulan ini (bypass pilihan skop).
  final String? groupId;

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  late TxType _type;
  late bool _isBill;
  final _amount = TextEditingController();
  final _note = TextEditingController();
  late String _category;
  late DateTime _date;
  late String? _scope; // null = personal, else groupId
  List<Group> _groups = [];

  @override
  void initState() {
    super.initState();
    final e = widget.edit;
    _type = e?.type ?? TxType.expense;
    _isBill = e?.isBill ?? false;
    _amount.text = e != null ? e.amount.toString() : '';
    _note.text = e?.note ?? '';
    _category = e?.category ?? kDefaultCategories[_type]!.first;
    _date = e?.date ?? DateTime.now();
    _scope = e?.groupId ?? widget.groupId;
  }

  void _refreshCategory() {
    final cats = kDefaultCategories[_type]!;
    if (!cats.contains(_category)) _category = cats.first;
  }

  @override
  Widget build(BuildContext context) {
    final t = L(ref.watch(localeProvider));
    _groups = ref.watch(groupsProvider);
    final cats = kDefaultCategories[_type]!;
    final lockedScope = widget.groupId != null || widget.edit != null;

    return Scaffold(
      appBar: AppBar(
          title: Text(widget.edit != null
              ? t.tr('editTransaction')
              : t.tr('addTransaction'))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            if (!lockedScope)
              DropdownButtonFormField<String?>(
                value: _scope,
                items: [
                  DropdownMenuItem(
                      value: null, child: Text(t.tr('personal'))),
                  ..._groups.map((g) => DropdownMenuItem(
                      value: g.id, child: Text(g.name))),
                ],
                onChanged: (v) => setState(() => _scope = v),
                decoration: InputDecoration(
                    labelText: t.tr('groups'), border: const OutlineInputBorder()),
              ),
            if (!lockedScope) const SizedBox(height: 16),
            SegmentedButton<TxType>(
              segments: [
                ButtonSegment(value: TxType.expense, label: Text(t.tr('expense'))),
                ButtonSegment(value: TxType.income, label: Text(t.tr('income'))),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() {
                _type = s.first;
                _refreshCategory();
              }),
            ),
            const SizedBox(height: 16),
            if (_scope != null) ...[
              CheckboxListTile(
                value: _isBill,
                onChanged: (v) => setState(() => _isBill = v ?? false),
                title: Text(t.tr('bills')),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 8),
            ],
            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                  labelText: t.tr('amount'), border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _category,
              items: cats
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
              decoration: InputDecoration(
                  labelText: t.tr('category'), border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t.tr('date')),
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
              decoration: InputDecoration(
                  labelText: t.tr('note'), border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: Text(t.tr('save')),
            ),
            if (widget.edit != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      content: Text(t.tr('confirmDelete')),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: Text(t.tr('cancel'))),
                        TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: Text(t.tr('delete'))),
                      ],
                    ),
                  );
                  if (ok == true) {
                    await ref
                        .read(transactionsProvider.notifier)
                        .delete(widget.edit!.id);
                    if (mounted) Navigator.pop(context);
                  }
                },
                child: Text(t.tr('delete')),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _save() async {
    final t = L(ref.watch(localeProvider));
    final amt = double.tryParse(_amount.text);
    if (amt == null || amt <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${t.tr('amount')}?')));
      return;
    }
    final tx = Transaction(
      id: widget.edit?.id,
      type: _type,
      amount: amt,
      category: _category,
      date: _date,
      note: _note.text.isEmpty ? null : _note.text,
      groupId: _scope,
      isBill: _isBill,
    );
    if (widget.edit != null) {
      await ref.read(transactionsProvider.notifier).update(tx);
    } else {
      await ref.read(transactionsProvider.notifier).add(tx);
    }
    if (mounted) Navigator.pop(context);
  }
}
