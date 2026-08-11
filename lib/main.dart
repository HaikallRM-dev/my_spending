// File path: lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'home_page.dart';
import 'database_helper.dart';
import 'settings_screen.dart';
import 'login_screen.dart';
import 'services/settings_service.dart';

void main() {
  // Setup database factory betul untuk web (WASM) sebelum buka app.
  DatabaseHelper.setupDatabaseFactory();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late SettingsService _settings;
  int _tab = 0;
  bool _ready = false;
  bool _loggedIn = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _settings = await SettingsService.init();
    if (mounted) setState(() => _ready = true);
  }

  void _onSettingsChanged() => setState(() {});

  // Tukar ke skrin utama (Home + Settings) bila login berjaya.
  void _handleSignedIn() => setState(() => _loggedIn = true);

  // Tukar balik ke skrin login (logout).
  void _handleSignedOut() => setState(() => _loggedIn = false);

  Widget _buildShell() {
    return Scaffold(
      body: [
        HomePage(settings: _settings),
        SettingsScreen(
          settings: _settings,
          onChanged: _onSettingsChanged,
          onSignOut: _handleSignedOut,
        ),
      ][_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.group), label: 'Groups'),
          NavigationDestination(
              icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    // Sebelum login: papar skrin Login.
    if (!_loggedIn) {
      return MaterialApp(
        title: 'My Spending',
        debugShowCheckedModeBanner: false,
        locale: _settings.locale,
        supportedLocales: const [Locale('ms'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        themeMode: _settings.themeMode,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.white,
          brightness: Brightness.light,
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.black,
          brightness: Brightness.dark,
        ),
        home: LoginScreen(
          settings: _settings,
          onSignedIn: _handleSignedIn,
        ),
      );
    }

    // Dah login: papar shell utama.
    return MaterialApp(
      title: 'My Spending',
      debugShowCheckedModeBanner: false,
      locale: _settings.locale,
      supportedLocales: const [Locale('ms'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      themeMode: _settings.themeMode,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.black,
        brightness: Brightness.dark,
      ),
      home: _buildShell(),
    );
  }
}
