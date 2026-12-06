import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// ViewModel untuk login, register, dan logout.
class AuthViewModel extends ChangeNotifier {
  GoTrueClient get _auth => Supabase.instance.client.auth;

  bool loading = false;
  String? error;
  String? info;

  User? get user => _auth.currentUser;

  String get email => user?.email ?? '-';

  String get displayName {
    final n = user?.userMetadata?['name'];
    if (n is String && n.trim().isNotEmpty) return n.trim();
    return email.split('@').first;
  }

  void clearMessages() {
    error = null;
    info = null;
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    loading = true;
    error = null;
    info = null;
    notifyListeners();
    try {
      await _auth.signInWithPassword(email: email, password: password);
      loading = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      error = e.message;
    } catch (e) {
      error = 'Terjadi kesalahan: $e';
    }
    loading = false;
    notifyListeners();
    return false;
  }

  Future<bool> signUp(String name, String email, String password) async {
    loading = true;
    error = null;
    info = null;
    notifyListeners();
    try {
      final res = await _auth.signUp(
        email: email,
        password: password,
        data: {'name': name},
      );
      if (res.session == null) {
        info = 'Registrasi berhasil. Cek email untuk konfirmasi, lalu login.';
      }
      loading = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      error = e.message;
    } catch (e) {
      error = 'Terjadi kesalahan: $e';
    }
    loading = false;
    notifyListeners();
    return false;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
