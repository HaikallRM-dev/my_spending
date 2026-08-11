// File path: lib/home_page.dart
//
// HomePage = skrin utama. Tunjuk senarai kumpulan (group) yang disimpan
// dalam SQLite. Ada search, filter chips, dan butang + untuk cipta group baru.

import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'models/group.dart';
import 'create_group_modal.dart';
import 'group_detail_page.dart';
import 'services/settings_service.dart';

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

  @override
  void initState() {
    super.initState();
    _initSettings();
    _loadGroups(); // bila skrin buka, baca data dari DB
  }

  Future<void> _initSettings() async {
    _settings = widget.settings ?? await SettingsService.init();
    if (mounted) setState(() {});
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
                              _loadGroups();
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

              // Bottom bar: nav pill + FAB
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Nav pill (hiasan)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.home,
                                  color: Colors.black, size: 20),
                            ),
                            const SizedBox(width: 16),
                            Icon(Icons.settings,
                                color: Colors.grey.shade400, size: 20),
                          ],
                        ),
                      ),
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
      final newGroup = Group(
        title: result['title'],
        category: result['category'],
        type: result['type'] ?? 'personal',
        currency: result['currency'] ?? 'MYR',
      );
      await DatabaseHelper.instance.insertGroup(newGroup);
      _loadGroups(); // refresh senarai
    }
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
