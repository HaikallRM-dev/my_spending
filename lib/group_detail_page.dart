// File path: lib/group_detail_page.dart
//
// Skrin detail untuk satu group. Tunjuk total spent + senarai transaksi
// yang disimpan dalam SQLite. Boleh tambah transaksi baru, EDIT (tap),
// PADAM, tapis ikut bulan, dan lihat CHART (pie + bar trend).

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'database_helper.dart';
import 'models/group.dart';
import 'models/transaction.dart';
import 'services/ocr_service.dart';
import 'services/settings_service.dart';
import 'utils/money.dart';
import 'reports/charts.dart';

class GroupDetailPage extends StatefulWidget {
  final Group group;
  final SettingsService settings;

  const GroupDetailPage(
      {super.key, required this.group, required this.settings});

  @override
  State<GroupDetailPage> createState() => _GroupDetailPageState();
}

class _GroupDetailPageState extends State<GroupDetailPage> {
  List<ExpenseTransaction> _transactions = [];
  DateTime _filterMonth =
      DateTime(DateTime.now().year, DateTime.now().month, 1);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Baca transaksi + kira total untuk group ni.
  Future<void> _loadData() async {
    final txs = await DatabaseHelper.instance
        .getTransactionsForGroup(widget.group.id!);
    setState(() {
      _transactions = txs;
    });
  }

  // Tapis ikut bulan yang dipilih.
  List<ExpenseTransaction> get _filteredTxs {
    return _transactions.where((t) {
      final d = DateTime.fromMillisecondsSinceEpoch(t.dateMillis);
      return d.year == _filterMonth.year && d.month == _filterMonth.month;
    }).toList();
  }

  String _format(double value) =>
      Money.format(value, widget.group.currency);

  @override
  Widget build(BuildContext context) {
    final shown = _filteredTxs;
    final shownTotal =
        shown.fold(0.0, (s, e) => s + e.amount);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.group.title,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month, color: Colors.black),
            onPressed: _pickMonth,
            tooltip: 'Tukar bulan',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Kad ringkasan: Total spent (ikut bulan dipilih)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Color(widget.group.colorValue),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total (${_monthLabel(_filterMonth)})',
                        style: const TextStyle(
                            color: Colors.black54, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _format(shownTotal),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${widget.group.currency} • ${widget.group.role}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Chart: pie + bar (data ikut bulan dipilih)
            if (shown.isNotEmpty) ...[
              const Text('Perbelanjaan mengikut kategori',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black)),
              const SizedBox(height: 8),
              CategoryPieChart(txs: shown, currency: widget.group.currency),
              const SizedBox(height: 16),
              const Text('Aliran 6 bulan',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black)),
              const SizedBox(height: 8),
              MonthlyTrendChart(txs: _transactions),
              const SizedBox(height: 16),
            ],

            // Tajuk bahagian transaksi
            Text(
              'Transactions (${shown.length})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),

            // Senarai transaksi atau placeholder kosong
            Expanded(
              child: shown.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 48,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No transactions recorded yet',
                            style: TextStyle(
                                color: Colors.grey.shade500, fontSize: 14),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: shown.length,
                      itemBuilder: (context, index) {
                        final tx = shown[index];
                        return Dismissible(
                          key: Key('tx-${tx.id}'),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            color: Colors.red,
                            child: const Icon(Icons.delete,
                                color: Colors.white),
                          ),
                          confirmDismiss: (dir) async {
                            return await _confirmDelete(tx);
                          },
                          onDismissed: (_) => _deleteTx(tx),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border:
                                  Border.all(color: Colors.grey.shade200),
                            ),
                            child: InkWell(
                              onTap: () => _openEditTransaction(tx),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          tx.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${tx.category} • ${_formatDate(tx.dateMillis)}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    _format(tx.amount),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Tap untuk edit, swipe kiri untuk padam.
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      // Dua butang: kamera (scan resit) + manual add
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'scan',
            onPressed: _scanReceipt,
            backgroundColor: Colors.black,
            child: const Icon(Icons.camera_alt, color: Colors.white),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'add',
            onPressed: _openAddTransaction,
            backgroundColor: Colors.grey[800],
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ],
      ),
    );
  }

  // Pilih bulan untuk filter.
  Future<void> _pickMonth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _filterMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'Pilih bulan',
    );
    if (picked != null) {
      setState(() =>
          _filterMonth = DateTime(picked.year, picked.month, 1));
    }
  }

  // Modal tambah transaksi (simple dialog).
  Future<void> _openAddTransaction() async {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    String category = widget.group.category;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Transaction'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'e.g. Lunch, Grab',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Amount (${widget.group.currency})',
                  hintText: '0.00',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: category,
                items: ['Travel', 'Food', 'Bills', 'Shopping', 'Others']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => category = v!,
                decoration: const InputDecoration(labelText: 'Category'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final title = titleCtrl.text.trim();
              final amount = double.tryParse(amountCtrl.text.trim()) ?? 0.0;
              if (title.isEmpty || amount <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Isi description & amount sah')),
                );
                return;
              }
              Navigator.pop(ctx, {
                'title': title,
                'amount': amount,
                'category': category,
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
            child: const Text('Add', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (result != null) {
      final tx = ExpenseTransaction(
        groupId: widget.group.id!,
        title: result['title'],
        amount: result['amount'],
        category: result['category'],
        dateMillis: DateTime.now().millisecondsSinceEpoch,
      );
      await DatabaseHelper.instance.insertTransaction(tx);
      _loadData(); // refresh total + senarai
    }
  }

  // Tap transaksi -> buka modal edit.
  Future<void> _openEditTransaction(ExpenseTransaction tx) async {
    final titleCtrl = TextEditingController(text: tx.title);
    final amountCtrl =
        TextEditingController(text: tx.amount.toStringAsFixed(2));
    String category = tx.category;

    final result = await showDialog<Map<String, dynamic>?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Transaction'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                    labelText: 'Amount (${widget.group.currency})'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: category,
                items: ['Travel', 'Food', 'Bills', 'Shopping', 'Others']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => category = v!,
                decoration: const InputDecoration(labelText: 'Category'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final title = titleCtrl.text.trim();
              final amount = double.tryParse(amountCtrl.text.trim()) ?? 0.0;
              if (title.isEmpty || amount <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Isi description & amount')),
                );
                return;
              }
              Navigator.pop(ctx, {
                'title': title,
                'amount': amount,
                'category': category,
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (result != null) {
      final updated = tx.copyWith(
        title: result['title'],
        amount: result['amount'],
        category: result['category'],
      );
      await DatabaseHelper.instance.updateTransaction(updated);
      _loadData();
    }
  }

  // Sahkan padam.
  Future<bool> _confirmDelete(ExpenseTransaction tx) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Padam transaksi?'),
        content: Text('${tx.title} • ${_format(tx.amount)}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Padam'),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _deleteTx(ExpenseTransaction tx) async {
    await DatabaseHelper.instance.deleteTransaction(tx.id!);
    _loadData();
  }

  // Ambil gambar resit / pilih dari album, then OCR baca text & auto-isi.
  Future<void> _scanReceipt() async {
    final ImageSource? source = await showDialog<ImageSource>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Scan Receipt'),
        content: const Text('Ambil gambar resit atau pilih dari album?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, ImageSource.camera),
            child: const Text('Kamera'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ImageSource.gallery),
            child: const Text('Album'),
          ),
        ],
      ),
    );
    if (source == null) return;

    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);
    if (image == null) return;
    if (!mounted) return;

    // Tunjuk loading sambil OCR jalan.
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Membaca resit...'),
          ],
        ),
      ),
    );

    try {
      final ocr = OcrService();
      final result = await ocr.recognize(image.path, onProgress: (_) {});

      if (!mounted) return;
      Navigator.pop(context); // tutup loading

      // Auto-isi borang confirm dengan data dari OCR.
      final titleCtrl = TextEditingController(text: result.description);
      final amountCtrl = TextEditingController(
          text: result.amount?.toStringAsFixed(2) ?? '');
      String category = widget.group.category;

      final saved = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Confirm Receipt'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: true),
                  decoration: InputDecoration(
                      labelText: 'Amount (${widget.group.currency})'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  items: ['Travel', 'Food', 'Bills', 'Shopping', 'Others']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => category = v!,
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
                const SizedBox(height: 12),
                if (result.dateText != null)
                  Text('Tarikh dikesan: ${result.dateText}',
                      style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final amt =
                    double.tryParse(amountCtrl.text.trim()) ?? 0.0;
                if (titleCtrl.text.trim().isEmpty || amt <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Isi description & amount')),
                  );
                  return;
                }
                Navigator.pop(ctx, true);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );

      if (saved == true) {
        final tx = ExpenseTransaction(
          groupId: widget.group.id!,
          title: titleCtrl.text.trim(),
          amount: double.tryParse(amountCtrl.text.trim()) ?? 0.0,
          category: category,
          dateMillis: DateTime.now().millisecondsSinceEpoch,
        );
        await DatabaseHelper.instance.insertTransaction(tx);
        _loadData();
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('OCR gagal: $e')),
      );
    }
  }

  // Tukar epoch millis ke tarikh pendek "12 Aug".
  String _formatDate(int millis) {
    final d = DateTime.fromMillisecondsSinceEpoch(millis);
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${months[d.month - 1]}';
  }

  String _monthLabel(DateTime m) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[m.month - 1]} ${m.year}';
  }
}
