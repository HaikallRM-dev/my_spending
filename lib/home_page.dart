// File path: lib/home_page.dart
//
// HomePage = skrin utama. Tunjuk senarai kumpulan (group) yang disimpan
// dalam SQLite. Ada search, filter chips, dan butang + untuk cipta group baru.

import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'models/group.dart';
import 'models/transaction.dart';
import 'create_group_modal.dart';
import 'group_detail_page.dart';
import 'services/settings_service.dart';
import 'utils/money.dart';

class HomePage extends StatefulWidget {
  final SettingsService? settings;

  const HomePage({super.key, this.settings});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Group> _allGroups = []; // simpan semua group dari DB
  List<Group> _filteredGroups = []; // yang sedang dipaparkan (lepas filter)
  String _searchText = '';
  String _activeFilter = 'All'; // All / Personal / Multiple / Archived
  late SettingsService _settings;

  // Data untuk dashboard personal.
  List<ExpenseTransaction> _allTxs = [];
  double _monthTotal = 0.0;
  final DateTime _dashMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);

  @override
  void initState() {
    super.initState();
    _initSettings();
    _loadGroups();
    _loadDashboard();
  }

  Future<void> _initSettings() async {
    _settings = widget.settings ?? await SettingsService.init();
    if (mounted) setState(() {});
  }

  // Dashboard personal: semua transaksi + total bulan ini.
  Future<void> _loadDashboard() async {
    final txs = await DatabaseHelper.instance.getAllTransactions();
    final total = await DatabaseHelper.instance.getMonthlyTotalAll(_dashMonth);
    if (mounted) {
      setState(() {
        _allTxs = txs;
        _monthTotal = total;
      });
    }
  }

  // Refresh kedua-dua group list dan dashboard.
  Future<void> _refreshAll() async {
    await _loadGroups();
    await _loadDashboard();
  }

  // Baca semua group dari database.
  Future<void> _loadGroups() async {
    final groups = await DatabaseHelper.instance.getAllGroups();
    setState(() {
      _allGroups = groups;
      _applyFilters();
    });
  }

  // Gabungkan search + filter chips untuk dapatkan senarai yang dipaparkan.
  void _applyFilters() {
    List<Group> result = _allGroups;

    // 1) Filter ikut chip
    if (_activeFilter == 'Personal') {
      result = result.where((g) => g.type == 'personal').toList();
    } else if (_activeFilter == 'Multiple') {
      result = result.where((g) => g.type == 'multiple').toList();
    } else if (_activeFilter == 'Archived') {
      result = result.where((g) => g.archived == 1).toList();
    } else {
      // 'All' -> tunjuk yang tak diarkib sahaja
      result = result.where((g) => g.archived == 0).toList();
    }

    // 2) Filter ikut teks search (case-insensitive)
    if (_searchText.isNotEmpty) {
      result = result
          .where((g) => g.title.toLowerCase().contains(_searchText.toLowerCase()))
          .toList();
    }

    setState(() {
      _filteredGroups = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===== DASHBOARD PERSONAL =====
              _buildDashboard(),
              const SizedBox(height: 24),

              // Header Row: "My Groups." dan butang add
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'My Groups.',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.add, color: Colors.black),
                      // Header + buka juga modal cipta group
                      onPressed: _openCreateModal,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Manage your groups and track your expenses.',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 20),

              // Search Bar (functional)
              TextField(
                onChanged: (value) {
                  _searchText = value;
                  _applyFilters();
                },
                decoration: InputDecoration(
                  hintText: 'Search groups...',
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  prefixIcon: const Icon(Icons.search, color: Colors.black),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                ),
              ),
              const SizedBox(height: 16),

              // Filter Chips (functional)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('All'),
                    const SizedBox(width: 8),
                    _buildFilterChip('Personal'),
                    const SizedBox(width: 8),
                    _buildFilterChip('Multiple'),
                    const SizedBox(width: 8),
                    _buildFilterChip('Archived'),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Senarai group (atau mesej kosong)
              Expanded(
                child: _filteredGroups.isEmpty
                    ? Center(
                        child: Text(
                          _allGroups.isEmpty
                              ? 'No groups yet. Tap + to create one.'
                              : 'No groups match your filters.',
                          style: TextStyle(color: Colors.grey.shade500),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _filteredGroups.length,
                        itemBuilder: (context, index) {
                          final group = _filteredGroups[index];
                          return InkWell(
                            onTap: () async {
                              // Pergi ke detail, then refresh bila balik
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      GroupDetailPage(group: group, settings: _settings),
                                ),
                              );
                              _refreshAll();
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: Colors.grey.shade100,
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  // Ikon box group
                                  Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: Color(group.colorValue),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        Icons.account_balance_wallet_outlined,
                                        color: Colors.black54,
                                        size: 24,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  // Tajuk & subtitle
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          group.title,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Text('🇲🇾 ',
                                                style: TextStyle(fontSize: 12)),
                                            Text(
                                              '${group.currency} • ${group.role}',
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.grey.shade600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Kategori info
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        group.category,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'tap to open',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),

              // Bottom bar: FAB cipta group sahaja.
              // (Tukar tab Group/Settings guna NavigationBar di bar bawah app.)
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // FAB cipta group
                      FloatingActionButton(
                        onPressed: _openCreateModal,
                        backgroundColor: Colors.black,
                        elevation: 4,
                        child: const Icon(Icons.add,
                            color: Colors.white, size: 28),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Buka modal cipta group, then simpan ke DB bila tutup.
  Future<void> _openCreateModal() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CreateGroupModal(settings: _settings),
    );

    if (result != null) {
      try {
        final newGroup = Group(
          title: result['title'],
          category: result['category'],
          type: result['type'] ?? 'personal',
        );
        await DatabaseHelper.instance.insertGroup(newGroup);
        _refreshAll(); // refresh senarai + dashboard
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Kumpulan berjaya ditambah')),
          );
        }
      } catch (e) {
        // Papar error (jika insert DB gagal) supaya tak senyap.
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal tambah: $e')),
          );
        }
      }
    }
  }

  // ===== DASHBOARD PERSONAL =====
  // Card overview (emerald gradient) + recent transactions + stats.
  Widget _buildDashboard() {
    final monthLabel = _monthLabel(_dashMonth);
    final recent = _allTxs.take(4).toList();
    // Kira bilangan group aktif.
    final activeGroups = _allGroups.where((g) => g.archived == 0).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Card overview utama.
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F766E), Color(0xFF14B8A6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F766E).withValues(alpha: 0.25),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total spent · $monthLabel',
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 13),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$activeGroups groups',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                Money.format(_monthTotal, _settings.defaultCurrency),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _dashStat('Transactions', '${_allTxs.length}'),
                  const SizedBox(width: 24),
                  _dashStat('This month', '${recent.length}'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Recent transactions (atau kosong).
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87),
            ),
            TextButton(
              onPressed: _loadDashboard,
              child: const Text('Refresh',
                  style: TextStyle(color: Color(0xFF0F766E))),
            ),
          ],
        ),
        recent.isEmpty
            ? Text(
                'No transactions yet. Add one inside a group.',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
              )
            : Column(
                children: recent
                    .map((tx) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border:
                                Border.all(color: Colors.grey.shade200),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0F766E)
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.receipt_long_outlined,
                                    color: Color(0xFF0F766E), size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tx.title,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      tx.category,
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                Money.format(tx.amount,
                                    _settings.defaultCurrency),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Color(0xFF0F766E)),
                              ),
                            ],
                          ),
                        ))
                    .toList(),
              ),
      ],
    );
  }

  Widget _dashStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  String _monthLabel(DateTime m) {
    const months = [
      'Jan', 'Feb', 'Mac', 'Apr', 'Mei', 'Jun',
      'Jul', 'Ogs', 'Sep', 'Okt', 'Nov', 'Dis'
    ];
    return '${months[m.month - 1]} ${m.year}';
  }

  // Helper untuk filter pill
  Widget _buildFilterChip(String label) {
    final isSelected = _activeFilter == label;
    return GestureDetector(
      onTap: () {
        _activeFilter = label;
        _applyFilters();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.black : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
