/// ---- SEAM: Authentication ----
/// Prototaip guna mock login (terus masuk tanpa server).
/// Bila nak live: ganti implementasi dengan Firebase Auth / Supabase Auth /
/// custom backend. UI hanya panggil interface ini, jadi tak perlu ubah skrin.
abstract class AuthService {
  Future<bool> signIn(String email, String password);
  Future<void> signOut();
  bool get isSignedIn;
}

class MockAuthService implements AuthService {
  bool _signedIn = false;

  @override
  bool get isSignedIn => _signedIn;

  @override
  Future<bool> signIn(String email, String password) async {
    // TODO(pasaran): validasi sebenar dengan backend.
    // Prototaip terima apa sahaja (demo).
    await Future.delayed(const Duration(milliseconds: 300));
    _signedIn = true;
    return true;
  }

  @override
  Future<void> signOut() async {
    _signedIn = false;
  }
}
