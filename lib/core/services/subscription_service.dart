/// ---- SEAM: Subscription (iap) ----
/// Prototaip: subscription dianggap "percuma / belum langgan".
/// Bila nak live di iOS & Android, ganti implementasi dengan:
///   - iOS     : revenue_cat / in_app_purchase + App Store Connect
///   - Android : revenue_cat / in_app_purchase + Google Play Billing
/// Interface ini kekal sama supaya UI & gating ciri tak berubah.
enum Plan { free, premium }

abstract class SubscriptionService {
  Plan get currentPlan;
  /// Ciri premium contoh: had bilangan transaksi / export / multi-device sync.
  bool get isPremium;
  Future<bool> purchase(String productId);
  Future<void> restore();
}

class MockSubscriptionService implements SubscriptionService {
  Plan _plan = Plan.free;

  @override
  Plan get currentPlan => _plan;

  @override
  bool get isPremium => _plan == Plan.premium;

  @override
  Future<bool> purchase(String productId) async {
    // TODO(pasaran): panggil store kit sebenar.
    await Future.delayed(const Duration(milliseconds: 400));
    _plan = Plan.premium;
    return true;
  }

  @override
  Future<void> restore() async {
    // TODO(pasaran): restore purchase dari store.
  }
}
