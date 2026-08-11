import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sub = ref.watch(subscriptionProvider);
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tetapan')),
      body: ListView(
        children: [
          const _SectionTitle('Langganan'),
          ListTile(
            leading: const Icon(Icons.workspace_premium),
            title: Text(sub.isPremium ? 'Plan: Premium' : 'Plan: Percuma'),
            subtitle: const Text('Ciri premium: sync merentas peranti + export'),
            trailing: sub.isPremium
                ? const Chip(label: Text('Aktif'))
                : FilledButton(
                    onPressed: () async {
                      final ok = await sub.purchase('premium_monthly');
                      if (ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                            content: Text('Langganan demo diaktifkan')));
                        // paksa rebuild
                        // ignore: invalid_use_of_protected_member
                        ref.invalidate(subscriptionProvider);
                      }
                    },
                    child: const Text('Naik Taraf')),
          ),
          const _SectionTitle('Sync (Akan Datang)'),
          const ListTile(
            leading: Icon(Icons.cloud_sync),
            title: Text('Sync Web / iOS / Android'),
            subtitle: Text(
                'Prototaip simpan secara lokal (Hive). Sambung ke awan '
                'apabila akaun & langganan live.'),
          ),
          const _SectionTitle('Akaun'),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Log Keluar'),
            onTap: () async {
              await auth.signOut();
              if (context.mounted) {
                Navigator.of(context)
                  ..pop()
                  ..pop();
              }
            },
          ),
          const _SectionTitle('Mengenai'),
          const ListTile(
            title: Text('Versi'),
            subtitle: Text('0.1.0 (prototaip)'),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(text.toUpperCase(),
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12)),
      );
}
