import 'dart:ui';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/finance_viewmodel.dart';
import 'transaction_form_page.dart';
import 'widgets/common_widgets.dart';

/// Mengembalikan sapaan berbahasa Inggris sesuai waktu lokal saat ini.
String greetingForTime([DateTime? now]) {
  final hour = (now ?? DateTime.now()).hour;
  if (hour >= 5 && hour < 12) return 'Good Morning';
  if (hour >= 12 && hour < 17) return 'Good Afternoon';
  if (hour >= 17 && hour < 21) return 'Good Evening';
  return 'Good Night';
}

class DashboardPage extends StatelessWidget {
  final VoidCallback? onProfileTap;
  const DashboardPage({super.key, this.onProfileTap});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FinanceViewModel>();
    final auth = context.watch<AuthViewModel>();
    final name = auth.displayName;
    final greeting = greetingForTime();
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$greeting,',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.ink.withValues(alpha: 0.65),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              name,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: onProfileTap,
              child: CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.teal,
                backgroundImage: auth.avatarBytes != null
                    ? MemoryImage(auth.avatarBytes!)
                    : null,
                child: auth.avatarBytes == null
                    ? Text(
                        initial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
      body: GlassBackground(
        child: vm.loading && vm.transactions.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: () => vm.refresh(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
                  children: [
                    if (vm.error != null)
                      ErrorBanner(
                        message: vm.error!,
                        onRetry: () => vm.refresh(),
                      ),
                    _BalanceCard(
                      balance: vm.totalBalance,
                      hidden: auth.hideBalance,
                      onToggleHide: () => auth.updateSettings(
                        hideBalanceValue: !auth.hideBalance,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _MonthSwitcher(vm: vm),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryCard(
                            label: 'Pemasukan',
                            amount: vm.monthIncome,
                            color: AppColors.income,
                            backgroundColor: AppColors.incomeBg,
                            icon: Icons.arrow_downward_rounded,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SummaryCard(
                            label: 'Pengeluaran',
                            amount: vm.monthExpense,
                            color: AppColors.expense,
                            backgroundColor: AppColors.expenseBg,
                            icon: Icons.arrow_upward_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _ExpenseChartCard(vm: vm),
                    const SizedBox(height: 16),
                    _RecentCard(vm: vm),
                  ],
                ),
              ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final double balance;
  final bool hidden;
  final VoidCallback onToggleHide;

  const _BalanceCard({
    required this.balance,
    required this.hidden,
    required this.onToggleHide,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.28),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.90),
                  const Color(0xFF63A68B).withValues(alpha: 0.92),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.45),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Saldo',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    GestureDetector(
                      onTap: onToggleHide,
                      child: Icon(
                        hidden
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.white70,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    hidden ? 'Rp ••••••••' : Fmt.rupiah(balance),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthSwitcher extends StatelessWidget {
  final FinanceViewModel vm;
  const _MonthSwitcher({required this.vm});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: () => vm.changeMonth(-1),
          icon: const Icon(Icons.chevron_left),
        ),
        Text(
          Fmt.month(vm.selectedMonth),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        IconButton(
          onPressed: () => vm.changeMonth(1),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final Color backgroundColor;
  final IconData icon;

  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.color,
    required this.backgroundColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      backgroundColor: backgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(width: 8),
              // Expanded agar label tidak overflow di layar kecil / font besar
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              Fmt.rupiah(amount),
              style: TextStyle(
                color: color,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpenseChartCard extends StatelessWidget {
  final FinanceViewModel vm;
  const _ExpenseChartCard({required this.vm});

  @override
  Widget build(BuildContext context) {
    final data = vm.expenseBreakdown();
    final total = data.fold<double>(0, (s, e) => s + e.value);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pengeluaran per Kategori',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (data.isEmpty || total <= 0)
            const EmptyState(
              icon: Icons.pie_chart_outline,
              message: 'Belum ada pengeluaran di bulan ini.',
            )
          else ...[
            SizedBox(
              height: 180,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 44,
                  sections: [
                    for (var i = 0; i < data.length; i++)
                      PieChartSectionData(
                        value: data[i].value,
                        color: AppColors
                            .chartPalette[i % AppColors.chartPalette.length],
                        radius: 46,
                        showTitle: false,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < data.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors
                            .chartPalette[i % AppColors.chartPalette.length],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        data[i].key?.name ?? 'Tanpa kategori',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${(data[i].value / total * 100).toStringAsFixed(0)}%',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      Fmt.rupiah(data[i].value),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _RecentCard extends StatelessWidget {
  final FinanceViewModel vm;
  const _RecentCard({required this.vm});

  @override
  Widget build(BuildContext context) {
    final recent = vm.transactions.take(5).toList();

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(12, 0, 12, 4),
            child: Text(
              'Transaksi Terbaru',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          if (recent.isEmpty)
            const EmptyState(
              icon: Icons.receipt_long_outlined,
              message: 'Belum ada transaksi.\nTekan tombol + untuk mulai mencatat.',
            )
          else
            for (final t in recent)
              TransactionTile(
                trx: t,
                category: vm.categoryById(t.categoryId),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TransactionFormPage(transaction: t),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
