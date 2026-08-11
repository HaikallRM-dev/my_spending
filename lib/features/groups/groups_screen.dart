import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/models/group.dart';
import '../../core/providers.dart';
import 'group_detail_screen.dart';

class GroupsScreen extends ConsumerWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L(ref.watch(localeProvider));
    final groups = ref.watch(groupsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(t.tr('groups'))),
      body: groups.isEmpty
          ? Center(child: Text(t.tr('noGroups')))
          : ListView.builder(
              itemCount: groups.length,
              itemBuilder: (_, i) {
                final g = groups[i];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _color(g.colorHex),
                    child: const Icon(Icons.group, color: Colors.white),
                  ),
                  title: Text(g.name),
                  subtitle: g.description != null
                      ? Text('${t.tr('members')}: ${g.memberCount} • ${g.description}')
                      : Text('${t.tr('members')}: ${g.memberCount}'),
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => GroupDetailScreen(group: g))),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          content: Text('Padam "${g.name}" + semua rekod?'),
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
                        await ref.read(groupsProvider.notifier).delete(g.id);
                      }
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showAdd(context, ref, t),
      ),
    );
  }

  void _showAdd(BuildContext context, WidgetRef ref, L t) {
    final name = TextEditingController();
    final desc = TextEditingController();
    final members = TextEditingController(text: '1');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(t.tr('newGroup'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
                controller: name,
                decoration: InputDecoration(
                    labelText: t.tr('groupName'), border: const OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(
                controller: desc,
                decoration: InputDecoration(
                    labelText: t.tr('description'), border: const OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(
                controller: members,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                    labelText: t.tr('members'), border: const OutlineInputBorder())),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                final g = Group(
                  name: name.text.trim().isEmpty ? 'Kumpulan' : name.text.trim(),
                  description: desc.text.isEmpty ? null : desc.text,
                  memberCount: int.tryParse(members.text) ?? 1,
                );
                await ref.read(groupsProvider.notifier).add(g);
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(t.tr('save')),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Color _color(String? hex) {
    if (hex == null) return Colors.teal;
    return Color(int.parse(hex.replaceFirst('#', '0xff')));
  }
}
