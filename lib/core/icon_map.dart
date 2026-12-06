import 'package:flutter/material.dart';

/// Kategori menyimpan nama ikon (String) di database.
/// Class ini menerjemahkannya menjadi IconData.
class AppIcons {
  static const Map<String, IconData> all = {
    'restaurant': Icons.restaurant,
    'coffee': Icons.coffee,
    'directions_bus': Icons.directions_bus,
    'local_gas_station': Icons.local_gas_station,
    'school': Icons.school,
    'shopping_bag': Icons.shopping_bag,
    'receipt_long': Icons.receipt_long,
    'movie': Icons.movie,
    'sports_esports': Icons.sports_esports,
    'local_hospital': Icons.local_hospital,
    'home': Icons.home,
    'phone_android': Icons.phone_android,
    'payments': Icons.payments,
    'work': Icons.work,
    'card_giftcard': Icons.card_giftcard,
    'trending_up': Icons.trending_up,
    'savings': Icons.savings,
    'more_horiz': Icons.more_horiz,
  };

  static IconData byKey(String key) => all[key] ?? Icons.category;
}
