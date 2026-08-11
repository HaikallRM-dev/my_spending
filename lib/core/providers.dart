import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'data/spending_repository.dart';
import 'models/group.dart';
import 'models/transaction.dart';
import 'services/auth_service.dart';
import 'services/settings_service.dart';
import 'services/subscription_service.dart';
import 'utils/money.dart';

/// Repository boleh ditukar ke cloud impl kemudian tanpa ubah UI.
final repositoryProvider = Provider<SpendingRepository>((ref) {
  return HiveSpendingRepository();
});

final authProvider = Provider<AuthService>((ref) => MockAuthService());

final subscriptionProvider =
    Provider<SubscriptionService>((ref) => MockSubscriptionService());

/// Settings service (theme/locale/currency) — di-override dalam main.
final settingsProvider = Provider<SettingsService>((ref) {
  throw UnimplementedError('settingsProvider must be overridden in main');
});

final localeProvider = StateProvider<Locale>(
    (ref) => ref.watch(settingsProvider).locale);

final currencyProvider = StateProvider<String>(
    (ref) => ref.watch(settingsProvider).currencyCode);

/// Theme mode — baca dari settings, tapi ubah guna StateProvider ini
/// (supaya UI rebuild & tersimpan ke settings).
final themeModeProvider = StateProvider<ThemeMode>(
    (ref) => ref.watch(settingsProvider).themeMode);

final moneyFormatProvider =
    Provider<NumberFormat>((ref) => moneyFormatter(ref.watch(currencyProvider)));

final transactionsProvider =
    StateNotifierProvider<TransactionsNotifier, List<Transaction>>((ref) {
  return TransactionsNotifier(ref.watch(repositoryProvider));
});

class TransactionsNotifier extends StateNotifier<List<Transaction>> {
  TransactionsNotifier(this._repo) : super(const []);
  final SpendingRepository _repo;

  Future<void> load() async => state = await _repo.getAll();
  Future<void> add(Transaction tx) async {
    await _repo.add(tx);
    await load();
  }

  Future<void> update(Transaction tx) async {
    await _repo.update(tx);
    await load();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    await load();
  }
}

final groupsProvider = StateNotifierProvider<GroupsNotifier, List<Group>>((ref) {
  return GroupsNotifier(ref.watch(repositoryProvider), ref);
});

class GroupsNotifier extends StateNotifier<List<Group>> {
  GroupsNotifier(this._repo, this._ref) : super(const []);
  final SpendingRepository _repo;
  final Ref _ref;

  Future<void> load() async => state = await _repo.getGroups();
  Future<void> add(Group g) async {
    await _repo.addGroup(g);
    await load();
  }

  Future<void> update(Group g) async {
    await _repo.updateGroup(g);
    await load();
  }

  /// Padam kumpulan + semua transaksi miliknya, kemudian refresh personal.
  Future<void> delete(String id) async {
    await _repo.deleteGroup(id);
    await load();
    await _ref.read(transactionsProvider.notifier).load();
  }
}
