import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models/transaction_model.dart';
import '../viewmodels/finance_viewmodel.dart';
import 'transaction_form_page.dart';
import 'widgets/common_widgets.dart';

/// Riwayat transaksi + filter jenis, kategori, dan rentang tanggal.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String _type = 'all'; // all | income | expense
  String? _categoryId;
  DateTimeRange? _range;

  List<TransactionModel> _filtered(FinanceViewModel vm) {
    return vm.transactions.where((t) {
      if (_type != 'all' && t.type != _type) return false;
      if (_categoryId != null && t.categoryId != _categoryId) return false;
      if (_range != null) {
        final d = DateTime(t.date.year, t.date.month, t.date.day);
        if (d.isBefore(_range!.start) || d.isAfter(_range!.end)) return false;
      }
      return true;
    }).toList();
  }

  Future<void> _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: _range,
    );
    if (!mounted || picked == null) return; // Cegah setState jika widget sudah di-dispose
    setState(() => _range = picked);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FinanceViewModel>();
    final list = _filtered(vm);

    final validCat = vm.categories.any((c) => c.id == _categoryId)
        ? _categoryId
        : null;

    final income = list.where((t) => !t.isExpense).fold<double>(0, (s, t) => s + t.amount);
    final expense = list.where((t) => t.isExpense).fold<double>(0, (s, t) => s + t.amount);

    // Susun item: header tanggal + transaksi.
    final items = <Object>[];
    DateTime? last;
    for (final t in list) {
      if (last == null || last != t.date) {
        items.add(t.date);
        last = t.date;
      }
      items.add(t);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(
              children: [
                // Scroll horizontal agar chip filter tidak overflow di layar sempit
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final o in const [
                        ['all', 'Semua'],
                        ['income', 'Pemasukan'],
                        ['expense', 'Pengeluaran'],
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(o[1]),
                            selected: _type == o[0],
                            onSelected: (_) => setState(() => _type = o[0]),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        initialValue: validCat,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding:
                              EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Semua kategori'),
                          ),
                          for (final c in vm.categories)
                            DropdownMenuItem<String?>(
                              value: c.id,
                              child: Text(
                                '${c.name} (${c.isExpense ? 'keluar' : 'masuk'})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (v) => setState(() => _categoryId = v),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickRange,
                        icon: const Icon(Icons.date_range, size: 18),
                        label: Text(
                          _range == null
                              ? 'Tanggal'
                              : '${Fmt.shortDate(_range!.start)} - ${Fmt.shortDate(_range!.end)}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    if (_range != null)
                      IconButton(
                        tooltip: 'Hapus filter tanggal',
                        onPressed: () => setState(() => _range = null),
                        icon: const Icon(Icons.close),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '+ ${Fmt.rupiah(income)}',
                        style: const TextStyle(
                          color: AppColors.income,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '- ${Fmt.rupiah(expense)}',
                      style: const TextStyle(
                        color: AppColors.expense,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: vm.loading && vm.transactions.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () => vm.refresh(),
                    child: items.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              EmptyState(
                                icon: Icons.search_off,
                                message: 'Tidak ada transaksi yang cocok.',
                              ),
                            ],
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                            itemCount: items.length,
                            itemBuilder: (context, i) {
                              final it = items[i];
                              if (it is DateTime) {
                                return Padding(
                                  padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
                                  child: Text(
                                    Fmt.date(it),
                                    style: TextStyle(
                                      color: Colors.grey.shade700,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                );
                              }
                              final t = it as TransactionModel;
                              return Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.grey.shade200),
                                ),
                                child: TransactionTile(
                                  trx: t,
                                  category: vm.categoryById(t.categoryId),
                                  showDate: false,
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          TransactionFormPage(transaction: t),
                                    ),
                                  ),
                                  onLongPress: () =>
                                      deleteTransactionFlow(context, t),
                                ),
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}
