import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/format.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';

/// Satu-satunya tempat yang berbicara langsung dengan Supabase (database).
class SupabaseService {
  SupabaseClient get _c => Supabase.instance.client;

  String get _uid => _c.auth.currentUser!.id;

  // ---------------- Kategori ----------------

  Future<List<CategoryModel>> fetchCategories() async {
    final data = await _c.from('categories').select().order('name');
    return (data as List)
        .map((e) => CategoryModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> addCategory({
    required String name,
    required String type,
    required String icon,
    required int color,
  }) async {
    await _c.from('categories').insert({
      'user_id': _uid,
      'name': name,
      'type': type,
      'icon': icon,
      'color': color,
    });
  }

  Future<void> updateCategory({
    required String id,
    required String name,
    required String icon,
    required int color,
  }) async {
    await _c
        .from('categories')
        .update({'name': name, 'icon': icon, 'color': color}).eq('id', id);
  }

  Future<void> deleteCategory(String id) async {
    await _c.from('categories').delete().eq('id', id);
  }

  /// Kategori bawaan untuk user baru.
  Future<void> seedDefaultCategories() async {
    const defaults = <Map<String, dynamic>>[
      {'name': 'Makan & Minum', 'type': 'expense', 'icon': 'restaurant', 'color': 0xFFEF6C00},
      {'name': 'Transport', 'type': 'expense', 'icon': 'directions_bus', 'color': 0xFF0288D1},
      {'name': 'Kuliah', 'type': 'expense', 'icon': 'school', 'color': 0xFF5E35B1},
      {'name': 'Belanja', 'type': 'expense', 'icon': 'shopping_bag', 'color': 0xFFD81B60},
      {'name': 'Tagihan', 'type': 'expense', 'icon': 'receipt_long', 'color': 0xFF00897B},
      {'name': 'Hiburan', 'type': 'expense', 'icon': 'movie', 'color': 0xFFF9A825},
      {'name': 'Kesehatan', 'type': 'expense', 'icon': 'local_hospital', 'color': 0xFFE53935},
      {'name': 'Lainnya', 'type': 'expense', 'icon': 'more_horiz', 'color': 0xFF607D8B},
      {'name': 'Uang Saku', 'type': 'income', 'icon': 'payments', 'color': 0xFF2E9E6B},
      {'name': 'Gaji', 'type': 'income', 'icon': 'work', 'color': 0xFF00796B},
      {'name': 'Hadiah', 'type': 'income', 'icon': 'card_giftcard', 'color': 0xFFAB47BC},
      {'name': 'Lainnya', 'type': 'income', 'icon': 'more_horiz', 'color': 0xFF607D8B},
    ];
    final rows = defaults.map((d) => {...d, 'user_id': _uid}).toList();
    await _c.from('categories').insert(rows);
  }

  // ---------------- Transaksi ----------------

  Future<List<TransactionModel>> fetchTransactions() async {
    final data = await _c
        .from('transactions')
        .select()
        .order('trx_date', ascending: false)
        .order('created_at', ascending: false);
    return (data as List)
        .map((e) => TransactionModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> addTransaction({
    required String type,
    required double amount,
    required String? categoryId,
    required String note,
    required DateTime date,
  }) async {
    await _c.from('transactions').insert({
      'user_id': _uid,
      'type': type,
      'amount': amount,
      'category_id': categoryId,
      'note': note,
      'trx_date': Fmt.sqlDate(date),
    });
  }

  Future<void> updateTransaction({
    required String id,
    required String type,
    required double amount,
    required String? categoryId,
    required String note,
    required DateTime date,
  }) async {
    await _c.from('transactions').update({
      'type': type,
      'amount': amount,
      'category_id': categoryId,
      'note': note,
      'trx_date': Fmt.sqlDate(date),
    }).eq('id', id);
  }

  Future<void> deleteTransaction(String id) async {
    await _c.from('transactions').delete().eq('id', id);
  }
}
