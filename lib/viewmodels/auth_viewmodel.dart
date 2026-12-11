import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// ViewModel untuk autentikasi, profil pengguna, foto profil, dan preferensi akun.
class AuthViewModel extends ChangeNotifier {
  GoTrueClient get _auth => Supabase.instance.client.auth;

  StreamSubscription<AuthState>? _authSub;
  String? _loadedUserId;

  bool loading = false;
  String? error;
  String? info;

  Uint8List? _avatarBytes;
  Uint8List? get avatarBytes => _avatarBytes;

  // Preferensi Notifikasi
  bool notifDailyReminder = true;
  bool notifBudgetAlert = true;
  bool notifWeeklySummary = false;
  bool notifSecurityAlert = true;
  String reminderTime = '20:00';

  // Preferensi Pengaturan & Privasi
  bool hideBalance = false;
  String defaultTrxType = 'expense'; // 'expense' | 'income'
  bool confirmDelete = true;
  bool appPinEnabled = false;
  String? _appPin;

  AuthViewModel() {
    try {
      _initAuthListener();
    } catch (_) {
      // Aman jika diinstansiasi sebelum Supabase.initialize (misal saat testing).
    }
  }

  void _initAuthListener() {
    loadUserPreferences();
    _authSub = _auth.onAuthStateChange.listen((_) {
      loadUserPreferences();
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  User? get user {
    try {
      return _auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  String get email => user?.email ?? '-';

  String get displayName {
    final n = user?.userMetadata?['name'];
    if (n is String && n.trim().isNotEmpty) return n.trim();
    return email.split('@').first;
  }

  String get phone {
    final p = user?.userMetadata?['phone'];
    return p is String ? p.trim() : '';
  }

  String get bio {
    final b = user?.userMetadata?['bio'];
    return b is String ? b.trim() : '';
  }

  String _prefKey(String uid, String suffix) => 'uangku_${suffix}_$uid';

  Future<void> loadUserPreferences() async {
    String? uid;
    try {
      uid = user?.id;
    } catch (_) {
      return;
    }
    if (uid == null) {
      _loadedUserId = null;
      _avatarBytes = null;
      notifyListeners();
      return;
    }
    if (_loadedUserId == uid) return;
    _loadedUserId = uid;

    final prefs = await SharedPreferences.getInstance();
    final b64 = prefs.getString(_prefKey(uid, 'avatar'));
    if (b64 != null && b64.isNotEmpty) {
      try {
        _avatarBytes = base64Decode(b64);
      } catch (_) {
        _avatarBytes = null;
      }
    } else {
      _avatarBytes = null;
    }

    notifDailyReminder = prefs.getBool(_prefKey(uid, 'notif_daily')) ?? true;
    notifBudgetAlert = prefs.getBool(_prefKey(uid, 'notif_budget')) ?? true;
    notifWeeklySummary = prefs.getBool(_prefKey(uid, 'notif_weekly')) ?? false;
    notifSecurityAlert = prefs.getBool(_prefKey(uid, 'notif_security')) ?? true;
    reminderTime = prefs.getString(_prefKey(uid, 'reminder_time')) ?? '20:00';

    hideBalance = prefs.getBool(_prefKey(uid, 'hide_balance')) ?? false;
    defaultTrxType = prefs.getString(_prefKey(uid, 'default_trx')) ?? 'expense';
    confirmDelete = prefs.getBool(_prefKey(uid, 'confirm_delete')) ?? true;
    appPinEnabled = prefs.getBool(_prefKey(uid, 'pin_enabled')) ?? false;
    _appPin = prefs.getString(_prefKey(uid, 'pin_code'));

    notifyListeners();
  }

  Future<void> setProfilePhoto(Uint8List bytes) async {
    final uid = user?.id;
    if (uid == null) return;
    _avatarBytes = bytes;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey(uid, 'avatar'), base64Encode(bytes));
  }

  Future<void> removeProfilePhoto() async {
    final uid = user?.id;
    if (uid == null) return;
    _avatarBytes = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefKey(uid, 'avatar'));
  }

  Future<void> updateNotifications({
    bool? dailyReminder,
    bool? budgetAlert,
    bool? weeklySummary,
    bool? securityAlert,
    String? time,
  }) async {
    final uid = user?.id;
    if (uid == null) return;
    if (dailyReminder != null) notifDailyReminder = dailyReminder;
    if (budgetAlert != null) notifBudgetAlert = budgetAlert;
    if (weeklySummary != null) notifWeeklySummary = weeklySummary;
    if (securityAlert != null) notifSecurityAlert = securityAlert;
    if (time != null) reminderTime = time;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey(uid, 'notif_daily'), notifDailyReminder);
    await prefs.setBool(_prefKey(uid, 'notif_budget'), notifBudgetAlert);
    await prefs.setBool(_prefKey(uid, 'notif_weekly'), notifWeeklySummary);
    await prefs.setBool(_prefKey(uid, 'notif_security'), notifSecurityAlert);
    await prefs.setString(_prefKey(uid, 'reminder_time'), reminderTime);
  }

  Future<void> updateSettings({
    bool? hideBalanceValue,
    String? defaultTrx,
    bool? confirmDeleteValue,
  }) async {
    final uid = user?.id;
    if (uid == null) return;
    if (hideBalanceValue != null) hideBalance = hideBalanceValue;
    if (defaultTrx != null) defaultTrxType = defaultTrx;
    if (confirmDeleteValue != null) confirmDelete = confirmDeleteValue;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey(uid, 'hide_balance'), hideBalance);
    await prefs.setString(_prefKey(uid, 'default_trx'), defaultTrxType);
    await prefs.setBool(_prefKey(uid, 'confirm_delete'), confirmDelete);
  }

  Future<void> setAppPin(String? pin) async {
    final uid = user?.id;
    if (uid == null) return;
    final prefs = await SharedPreferences.getInstance();
    if (pin == null || pin.isEmpty) {
      appPinEnabled = false;
      _appPin = null;
      await prefs.setBool(_prefKey(uid, 'pin_enabled'), false);
      await prefs.remove(_prefKey(uid, 'pin_code'));
    } else {
      appPinEnabled = true;
      _appPin = pin;
      await prefs.setBool(_prefKey(uid, 'pin_enabled'), true);
      await prefs.setString(_prefKey(uid, 'pin_code'), pin);
    }
    notifyListeners();
  }

  bool verifyPin(String input) => _appPin == input;

  Future<String?> updatePersonalInfo({
    required String name,
    required String phone,
    required String bio,
  }) async {
    try {
      await _auth.updateUser(
        UserAttributes(
          data: {
            'name': name.trim(),
            'phone': phone.trim(),
            'bio': bio.trim(),
          },
        ),
      );
      notifyListeners();
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Gagal memperbarui profil: $e';
    }
  }

  Future<String?> changePassword(String newPassword) async {
    try {
      await _auth.updateUser(UserAttributes(password: newPassword));
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Gagal mengubah kata sandi: $e';
    }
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
      await loadUserPreferences();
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
      await loadUserPreferences();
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
    _loadedUserId = null;
    _avatarBytes = null;
    await _auth.signOut();
  }
}
