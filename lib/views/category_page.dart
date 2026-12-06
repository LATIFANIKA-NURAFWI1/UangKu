import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/category_model.dart';
import '../viewmodels/finance_viewmodel.dart';
import '../core/icon_map.dart';
import 'widgets/common_widgets.dart';

class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kategori'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Pengeluaran'),
              Tab(text: 'Pemasukan'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _CategoryList(type: 'expense'),
            _CategoryList(type: 'income'),
          ],
        ),
      ),
    );
  }
}

class _CategoryList extends StatelessWidget {
  final String type;
  const _CategoryList({required this.type});

  Future<void> _delete(BuildContext context, CategoryModel c) async {
    final ok = await confirmDialog(
      context,
      title: 'Hapus kategori "${c.name}"?',
      message: 'Transaksi dengan kategori ini akan menjadi "Tanpa kategori".',
    );
    if (!ok || !context.mounted) return;
    final err = await context.read<FinanceViewModel>().deleteCategory(c.id);
    if (!context.mounted) return;
    showSnack(context, err == null ? 'Kategori dihapus' : 'Gagal menghapus: $err');
  }

  void _openDialog(BuildContext context, {CategoryModel? category}) {
    showDialog(
      context: context,
      builder: (_) => CategoryDialog(category: category, type: type),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FinanceViewModel>();
    final cats = vm.categoriesOf(type);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        if (cats.isEmpty)
          const EmptyState(
            icon: Icons.category_outlined,
            message: 'Belum ada kategori.',
          ),
        for (final c in cats)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: c.colorValue.withValues(alpha: 0.15),
                child: Icon(c.iconData, color: c.colorValue),
              ),
              title: Text(
                c.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Edit',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _openDialog(context, category: c),
                  ),
                  IconButton(
                    tooltip: 'Hapus',
                    icon: const Icon(Icons.delete_outline, color: AppColors.expense),
                    onPressed: () => _delete(context, c),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _openDialog(context),
          icon: const Icon(Icons.add),
          label: const Text('Tambah kategori'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }
}

/// Dialog tambah / edit kategori (nama, ikon, warna).
class CategoryDialog extends StatefulWidget {
  final CategoryModel? category;
  final String type;
  const CategoryDialog({super.key, this.category, required this.type});

  @override
  State<CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<CategoryDialog> {
  late final TextEditingController _name;
  late String _icon;
  late int _color;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.category?.name ?? '');
    _icon = widget.category?.icon ?? 'restaurant';
    _color = widget.category?.color ?? AppColors.palette.first;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Nama wajib diisi');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });

    final vm = context.read<FinanceViewModel>();
    final String? err = widget.category == null
        ? await vm.addCategory(
            name: name,
            type: widget.type,
            icon: _icon,
            color: _color,
          )
        : await vm.updateCategory(
            id: widget.category!.id,
            name: name,
            icon: _icon,
            color: _color,
          );

    if (!mounted) return;
    if (err != null) {
      setState(() {
        _saving = false;
        _error = err;
      });
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.category == null ? 'Tambah Kategori' : 'Edit Kategori'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _name,
                maxLength: 30,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Nama kategori',
                  errorText: _error,
                ),
              ),
              const SizedBox(height: 8),
              const Text('Ikon', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in AppIcons.all.entries)
                    GestureDetector(
                      onTap: () => setState(() => _icon = e.key),
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor:
                            _icon == e.key ? Color(_color) : Colors.grey.shade200,
                        child: Icon(
                          e.value,
                          size: 20,
                          color: _icon == e.key ? Colors.white : Colors.black54,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Warna', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in AppColors.palette)
                    GestureDetector(
                      onTap: () => setState(() => _color = c),
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: Color(c),
                        child: _color == c
                            ? const Icon(Icons.check, size: 18, color: Colors.white)
                            : null,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Menyimpan...' : 'Simpan'),
        ),
      ],
    );
  }
}
