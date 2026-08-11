import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/providers.dart';
import '../../core/services/settings_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L(ref.watch(localeProvider));
    final settings = ref.watch(settingsProvider);
    final themeMode = ref.watch(themeModeProvider);
    final currency = ref.watch(currencyProvider);
    final sub = ref.watch(subscriptionProvider);

    return Scaffold(
      appBar: AppBar(title: Text(t.tr('settings'))),
      body: ListView(
        children: [
          _Section(t.tr('language')),
          RadioListTile(
            title: const Text('Bahasa Melayu'),
            value: 'ms',
            groupValue: settings.locale.languageCode,
            onChanged: (v) {
              ref.read(localeProvider.notifier).state = const Locale('ms');
              settings.setLocale('ms');
            },
          ),
          RadioListTile(
            title: const Text('English'),
            value: 'en',
            groupValue: settings.locale.languageCode,
            onChanged: (v) {
              ref.read(localeProvider.notifier).state = const Locale('en');
              settings.setLocale('en');
            },
          ),
          _Section(t.tr('theme')),
          RadioListTile(
            title: Text(t.tr('system')),
            value: ThemeMode.system,
            groupValue: themeMode,
            onChanged: (v) {
              ref.read(themeModeProvider.notifier).state = v!;
              settings.setThemeMode(v);
            },
          ),
          RadioListTile(
            title: Text(t.tr('light')),
            value: ThemeMode.light,
            groupValue: themeMode,
            onChanged: (v) {
              ref.read(themeModeProvider.notifier).state = v!;
              settings.setThemeMode(v);
            },
          ),
          RadioListTile(
            title: Text(t.tr('dark')),
            value: ThemeMode.dark,
            groupValue: themeMode,
            onChanged: (v) {
              ref.read(themeModeProvider.notifier).state = v!;
              settings.setThemeMode(v);
            },
          ),
          _Section(t.tr('currency')),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: DropdownButtonFormField<String>(
              value: currency,
              items: SettingsService.kCurrencies.keys
                  .map((c) => DropdownMenuItem(
                      value: c,
                      child: Text('$c (${SettingsService.symbolFor(c)})')))
                  .toList(),
              onChanged: (v) {
                ref.read(currencyProvider.notifier).state = v!;
                settings.setCurrencyCode(v);
              },
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
          ),
          _Section(t.tr('subscription')),
          ListTile(
            leading: const Icon(Icons.workspace_premium),
            title: Text(sub.isPremium ? 'Premium' : 'Percuma'),
            subtitle: const Text('Sync + export (akan datang)'),
            trailing: sub.isPremium
                ? const Chip(label: Text('Aktif'))
                : FilledButton(
                    onPressed: () async {
                      await sub.purchase('premium_monthly');
                      // ignore: invalid_use_of_protected_member
                      ref.invalidate(subscriptionProvider);
                    },
                    child: const Text('Naik Taraf'),
                  ),
          ),
          const _Section('Tentang'),
          const ListTile(title: Text('Versi'), subtitle: Text('0.2.0 (prototaip)')),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(text.toUpperCase(),
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12)),
      );
}
