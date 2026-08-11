import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/spending_repository.dart';
import 'models/transaction.dart';
import 'services/auth_service.dart';
import 'services/subscription_service.dart';

/// Repository boleh ditukar ke cloud impl kemudian tanpa ubah UI.
final repositoryProvider = Provider<SpendingRepository>((ref) {
  return HiveSpendingRepository();
});

final authProvider = Provider<AuthService>((ref) {
  return MockAuthService();
});

final subscriptionProvider = Provider<SubscriptionService>((ref) {
  return MockSubscriptionService();
});

/// Senarai transaksi (state). Mula kosong, diisi selepas init.
final transactionsProvider =
    StateNotifierProvider<TransactionsNotifier, List<Transaction>>((ref) {
  final repo = ref.watch(repositoryProvider);
  return TransactionsNotifier(repo);
});

class TransactionsNotifier extends StateNotifier<List<Transaction>> {
  TransactionsNotifier(this._repo) : super(const []);

  final SpendingRepository _repo;

  Future<void> load() async {
    state = await _repo.getAll();
  }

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
