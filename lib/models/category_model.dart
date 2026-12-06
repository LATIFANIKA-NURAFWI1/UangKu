import 'package:flutter/material.dart';
import '../core/icon_map.dart';

class CategoryModel {
  final String id;
  final String name;
  final String type; // 'income' | 'expense'
  final String icon;
  final int color;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> m) => CategoryModel(
        id: m['id'] as String,
        name: m['name'] as String,
        type: m['type'] as String,
        icon: (m['icon'] as String?) ?? 'more_horiz',
        color: (m['color'] as num?)?.toInt() ?? 0xFF607D8B,
      );

  Color get colorValue => Color(color);
  IconData get iconData => AppIcons.byKey(icon);
  bool get isExpense => type == 'expense';
}
