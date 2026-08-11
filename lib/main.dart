import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/localization/app_localizations.dart';
import 'core/providers.dart';
import 'core/services/settings_service.dart';
import 'features/groups/groups_screen.dart';
import 'features/home/home_screen.dart';
import 'features/settings/settings_screen.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  bool _ready = false;
  late SettingsService _settings;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _settings = await SettingsService.init();
    await ref.read(repositoryProvider).init();
    await ref.read(transactionsProvider.notifier).load();
    await ref.read(groupsProvider.notifier).load();
    if (mounted) setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final t = L(locale);

    return MaterialApp(
      title: 'My Spending',
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: const [Locale('ms'), Locale('en')],
      themeMode: themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      home: ProviderScope(
        overrides: [settingsProvider.overrideWithValue(_settings)],
        child: _Shell(t: t),
      ),
    );
  }
}

class _Shell extends ConsumerWidget {
  const _Shell({required this.t});
  final L t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: const <Widget>[
        HomeScreen(),
        GroupsScreen(),
        SettingsScreen(),
      ][ref.watch(_tabProvider)],
      bottomNavigationBar: NavigationBar(
        selectedIndex: ref.watch(_tabProvider),
        onDestinationSelected: (i) => ref.read(_tabProvider.notifier).state = i,
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home), label: t.tr('home')),
          NavigationDestination(icon: const Icon(Icons.group), label: t.tr('groups')),
          NavigationDestination(icon: const Icon(Icons.settings), label: t.tr('settings')),
        ],
      ),
    );
  }
}

final _tabProvider = StateProvider<int>((ref) => 0);
