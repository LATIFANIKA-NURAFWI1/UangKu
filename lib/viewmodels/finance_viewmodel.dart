import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../services/supabase_service.dart';

/// ViewModel utama: menyimpan data transaksi & kategori,
/// menghitung ringkasan, dan menyediakan fungsi CRUD untuk View.
class FinanceViewModel extends ChangeNotifier {
  final SupabaseService _svc = SupabaseService();

  List<CategoryModel> categories = [];
  List<TransactionModel> transactions = [];
  bool loading = false;
  String? error;

  DateTime selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  RealtimeChannel? _channel;
  bool _started = false;

  // ---------------- Lifecycle ----------------

  Future<void> start() async {
    if (_started) return;
    _started = true;
    loading = true;
    error = null;
    notifyListeners();

    await refresh();

    // User baru belum punya kategori -> isi kategori bawaan.
    if (_started && error == null && categories.isEmpty) {
      try {
        await _svc.seedDefaultCategories();
        await refresh();
      } catch (e) {
        if (!_started) return; // Jangan notify jika sudah di-stop
        error = _msg(e);
        notifyListeners();
      }
    }
    if (_started) _subscribe();
  }

  void stop() {
    final ch = _channel;
    if (ch != null) {
      Supabase.instance.client.removeChannel(ch);
      _channel = null;
    }
    _started = false;
    categories = [];
    transactions = [];
    loading = false;
    error = null;
  }

  /// Realtime: kalau data berubah di device lain, otomatis ikut ter-update.
  void _subscribe() {
    final client = Supabase.instance.client;
    _channel = client
        .channel('uangku-changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'transactions',
          callback: (payload) => refresh(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'categories',
          callback: (payload) => refresh(),
        )
        .subscribe();
  }

  Future<void> refresh() async {
    if (!_started) return;
    try {
      final cats = await _svc.fetchCategories();
      final trx = await _svc.fetchTransactions();
      if (!_started) return;
      categories = cats;
      transactions = trx;
      error = null;
    } catch (e) {
      error = _msg(e);
    }
    if (!_started) return; // Jangan notify jika sudah di-stop
    loading = false;
    notifyListeners();
  }

  String _msg(Object e) {
    if (e is PostgrestException) return e.message;
    if (e is AuthException) return e.message;
    return e.toString();
  }

  // ---------------- Perhitungan ----------------

  CategoryModel? categoryById(String? id) {
    if (id == null) return null;
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<CategoryModel> categoriesOf(String type) =>
      categories.where((c) => c.type == type).toList();

  double get totalIncome => transactions
      .where((t) => !t.isExpense)
      .fold<double>(0, (s, t) => s + t.amount);

  double get totalExpense => transactions
      .where((t) => t.isExpense)
      .fold<double>(0, (s, t) => s + t.amount);

  double get totalBalance => totalIncome - totalExpense;

  List<TransactionModel> get monthTransactions => transactions
      .where((t) =>
          t.date.year == selectedMonth.year &&
          t.date.month == selectedMonth.month)
      .toList();

  double get monthIncome => monthTransactions
      .where((t) => !t.isExpense)
      .fold<double>(0, (s, t) => s + t.amount);

  double get monthExpense => monthTransactions
      .where((t) => t.isExpense)
      .fold<double>(0, (s, t) => s + t.amount);

  /// Pengeluaran bulan terpilih dikelompokkan per kategori (terbesar dulu).
  List<MapEntry<CategoryModel?, double>> expenseBreakdown() {
    final map = <String?, double>{};
    for (final t in monthTransactions) {
      if (!t.isExpense) continue;
      map[t.categoryId] = (map[t.categoryId] ?? 0) + t.amount;
    }
    final list = map.entries
        .map((e) => MapEntry<CategoryModel?, double>(categoryById(e.key), e.value))
        .toList();
    list.sort((a, b) => b.value.compareTo(a.value));
    return list;
  }

  void changeMonth(int delta) {
    selectedMonth = DateTime(selectedMonth.year, selectedMonth.month + delta);
    notifyListeners();
  }

  // ---------------- CRUD Transaksi (return null = sukses, String = pesan error) ----------------

  Future<String?> addTransaction({
    required String type,
    required double amount,
    required String? categoryId,
    required String note,
    required DateTime date,
  }) async {
    try {
      await _svc.addTransaction(
        type: type,
        amount: amount,
        categoryId: categoryId,
        note: note,
        date: date,
      );
      await refresh();
      return null;
    } catch (e) {
      return _msg(e);
    }
  }

  Future<String?> updateTransaction({
    required String id,
    required String type,
    required double amount,
    required String? categoryId,
    required String note,
    required DateTime date,
  }) async {
    try {
      await _svc.updateTransaction(
        id: id,
        type: type,
        amount: amount,
        categoryId: categoryId,
        note: note,
        date: date,
      );
      await refresh();
      return null;
    } catch (e) {
      return _msg(e);
    }
  }

  Future<String?> deleteTransaction(String id) async {
    try {
      await _svc.deleteTransaction(id);
      await refresh();
      return null;
    } catch (e) {
      return _msg(e);
    }
  }

  // ---------------- CRUD Kategori ----------------

  Future<String?> addCategory({
    required String name,
    required String type,
    required String icon,
    required int color,
  }) async {
    try {
      await _svc.addCategory(name: name, type: type, icon: icon, color: color);
      await refresh();
      return null;
    } catch (e) {
      return _msg(e);
    }
  }

  Future<String?> updateCategory({
    required String id,
    required String name,
    required String icon,
    required int color,
  }) async {
    try {
      await _svc.updateCategory(id: id, name: name, icon: icon, color: color);
      await refresh();
      return null;
    } catch (e) {
      return _msg(e);
    }
  }

  Future<String?> deleteCategory(String id) async {
    try {
      await _svc.deleteCategory(id);
      await refresh();
      return null;
    } catch (e) {
      return _msg(e);
    }
  }
}
