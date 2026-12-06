class TransactionModel {
  final String id;
  final String? categoryId;
  final String type; // 'income' | 'expense'
  final double amount;
  final String note;
  final DateTime date;

  const TransactionModel({
    required this.id,
    required this.categoryId,
    required this.type,
    required this.amount,
    required this.note,
    required this.date,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> m) => TransactionModel(
        id: m['id'] as String,
        categoryId: m['category_id'] as String?,
        type: m['type'] as String,
        amount: (m['amount'] as num).toDouble(),
        note: (m['note'] as String?) ?? '',
        date: DateTime.parse(m['trx_date'] as String),
      );

  bool get isExpense => type == 'expense';
}
