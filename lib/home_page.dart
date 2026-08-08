// File path: lib/screens/home_page.dart

import 'package:flutter/material.dart';
import 'create_group_modal.dart';
import 'group_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Sample data for groups matching your design
  final List<Map<String, dynamic>> groups = [
    {
      'title': 'Transportation',
      'currency': 'MYR',
      'role': 'Owner',
      'amount': 'RM50.00',
      'color': const Color(0xFFD4EDBC), // Light lime green tint
    },
    {
      'title': 'Groceries',
      'currency': 'MYR',
      'role': 'Owner',
      'amount': 'RM71.35',
      'color': const Color(0xFFD4EDBC),
    },
    {
      'title': 'Makan',
      'currency': 'MYR',
      'role': 'Owner',
      'amount': 'RM148.70',
      'color': const Color(0xFFD4EDBC),
    },
  ];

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
              // Header Row: "My Groups." and Add button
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
                      onPressed: () async {
                        // Boleh juga letak fungsi yang sama pada butang header jika mahu
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Manage your groups and track your expenses.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 20),

              // Search Bar
              TextField(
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

              // Filter Chips (All, Personal, Multiple, Archived)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('All', true),
                    const SizedBox(width: 8),
                    _buildFilterChip('Personal', false),
                    const SizedBox(width: 8),
                    _buildFilterChip('Multiple', false),
                    const SizedBox(width: 8),
                    _buildFilterChip('Archived', false),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Groups List
              Expanded(
                child: ListView.builder(
                  itemCount: groups.length,
itemBuilder: (context, index) {
  final group = groups[index];
  return InkWell(
    onTap: () {
      // Navigasi ke skrin detail dengan menghantar data group tersebut
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => GroupDetailPage(group: group),
        ),
      );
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
          // Group Icon Box
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: group['color'],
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
          // Title and Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  group['title'],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Text('🇲🇾 ', style: TextStyle(fontSize: 12)),
                    Text(
                      '${group['currency']} • ${group['role']}',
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
          // Amount info
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'you spent',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                group['amount'],
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
},
      // Bottom Bar containing custom navigation pill and Floating Action Button
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Floating Pill Navigation Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                      child: const Icon(Icons.home, color: Colors.black, size: 20),
                    ),
                    const SizedBox(width: 16),
                    Icon(Icons.settings, color: Colors.grey.shade400, size: 20),
                  ],
                ),
              ),
              // Large black Floating Action Button (Dikemaskini dengan async/await & setState)
              FloatingActionButton(
                onPressed: () async {
                  // 1. Tunggu data dihantar balik dari CreateGroupModal
                  final result = await showModalBottomSheet<Map<String, dynamic>>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => const CreateGroupModal(),
                  );

                  // 2. Jika result tidak kosong/null, masukkan ke dalam senarai groups
                  if (result != null) {
                    setState(() {
                      groups.add({
                        'title': result['title'],
                        'currency': 'MYR',
                        'role': 'Owner',
                        'amount': 'RM0.00',
                        'color': const Color(0xFFD4EDBC),
                      });
                    });
                  }
                },
                backgroundColor: Colors.black,
                elevation: 4,
                child: const Icon(Icons.add, color: Colors.white, size: 28),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper widget for filter pills
  Widget _buildFilterChip(String label, bool isSelected) {
    return Container(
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
    );
  }
}