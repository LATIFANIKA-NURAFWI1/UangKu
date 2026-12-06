import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../models/category_model.dart';
import '../../models/transaction_model.dart';
import '../../viewmodels/finance_viewmodel.dart';

/// Kartu putih dengan sudut membulat, dipakai di banyak halaman.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: child,
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const EmptyState({super.key, required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}

class ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorBanner({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.expense.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.expense),
          const SizedBox(width: 8),
          Expanded(child: Text(message, style: const TextStyle(fontSize: 13))),
          TextButton(onPressed: onRetry, child: const Text('Coba lagi')),
        ],
      ),
    );
  }
}

/// Satu baris transaksi (ikon kategori, nama, catatan, nominal).
class TransactionTile extends StatelessWidget {
  final TransactionModel trx;
  final CategoryModel? category;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool showDate;

  const TransactionTile({
    super.key,
    required this.trx,
    required this.category,
    this.onTap,
    this.onLongPress,
    this.showDate = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = category?.colorValue ?? Colors.blueGrey;
    final sign = trx.isExpense ? '-' : '+';

    String? subtitle;
    if (showDate) {
      subtitle = trx.note.isEmpty
          ? Fmt.date(trx.date)
          : '${trx.note} • ${Fmt.date(trx.date)}';
    } else if (trx.note.isNotEmpty) {
      subtitle = trx.note;
    }

    return ListTile(
      onTap: onTap,
      onLongPress: onLongPress,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.15),
        child: Icon(category?.iconData ?? Icons.help_outline, color: color),
      ),
      title: Text(
        category?.name ?? 'Tanpa kategori',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: subtitle == null
          ? null
          : Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(
        '$sign${Fmt.rupiah(trx.amount)}',
        style: TextStyle(
          color: trx.isExpense ? AppColors.expense : AppColors.income,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = 'Hapus',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(
            confirmText,
            style: const TextStyle(color: AppColors.expense),
          ),
        ),
      ],
    ),
  );
  return result ?? false;
}

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Alur hapus transaksi (konfirmasi -> hapus -> pesan). Return true jika terhapus.
Future<bool> deleteTransactionFlow(
  BuildContext context,
  TransactionModel t,
) async {
  final vm = context.read<FinanceViewModel>();
  final ok = await confirmDialog(
    context,
    title: 'Hapus transaksi?',
    message: 'Transaksi ${Fmt.rupiah(t.amount)} akan dihapus permanen.',
  );
  if (!ok || !context.mounted) return false;
  final err = await vm.deleteTransaction(t.id);
  if (!context.mounted) return false;
  if (err != null) {
    showSnack(context, 'Gagal menghapus: $err');
    return false;
  }
  showSnack(context, 'Transaksi dihapus');
  return true;
}
