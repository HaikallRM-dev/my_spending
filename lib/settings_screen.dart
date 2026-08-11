// File path: lib/settings_screen.dart
//
// Settings screen: tukar bahasa (BM/English), tema (sistem/cerah/gelap),
// dan mata wang default. Simpan guna SettingsService.

import 'package:flutter/material.dart';
import 'services/settings_service.dart';
import 'utils/money.dart';

class SettingsScreen extends StatelessWidget {
  final SettingsService settings;
  final VoidCallback onChanged;
  final VoidCallback? onSignOut;

  const SettingsScreen(
      {super.key,
      required this.settings,
      required this.onChanged,
      this.onSignOut});

  @override
  Widget build(BuildContext context) {
    final locale = settings.locale;
    final theme = settings.themeMode;
    final currency = settings.defaultCurrency;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('BAHASA',
              style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 8),
          SegmentedButton<Locale>(
            segments: const [
              ButtonSegment(value: Locale('ms'), label: Text('Bahasa Melayu')),
              ButtonSegment(value: Locale('en'), label: Text('English')),
            ],
            selected: {locale},
            onSelectionChanged: (s) async {
              await settings.setLocale(s.first);
              onChanged();
            },
          ),
          const SizedBox(height: 24),
          const Text('TEMA',
              style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                  value: ThemeMode.system, label: Text('Sistem')),
              ButtonSegment(value: ThemeMode.light, label: Text('Cerah')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Gelap')),
            ],
            selected: {theme},
            onSelectionChanged: (s) async {
              await settings.setThemeMode(s.first);
              onChanged();
            },
          ),
          const SizedBox(height: 24),
          const Text('MATA WANG DEFAULT',
              style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: currency,
            items: Money.supported
                .map((c) => DropdownMenuItem(
                    value: c,
                    child: Text('$c (${Money.symbol(c)})')))
                .toList(),
            onChanged: (v) async {
              if (v != null) {
                await settings.setDefaultCurrency(v);
                onChanged();
              }
            },
            decoration: const InputDecoration(
                border: OutlineInputBorder()),
          ),
          const SizedBox(height: 32),
          const Divider(),
          if (onSignOut != null)
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Log Keluar'),
              onTap: onSignOut,
            ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('My Spending — Version 3'),
            subtitle: Text(
                'Prototype: groups, OCR scan, charts, multi-currency.'),
          ),
        ],
      ),
    );
  }
}
