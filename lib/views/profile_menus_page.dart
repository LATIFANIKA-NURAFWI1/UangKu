import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'widgets/common_widgets.dart';

/// Widget avatar profil yang menampilkan foto jika ada, atau inisial nama.
class ProfileAvatar extends StatelessWidget {
  final AuthViewModel auth;
  final double radius;
  final VoidCallback? onTap;
  final bool showEditBadge;

  const ProfileAvatar({
    super.key,
    required this.auth,
    this.radius = 34,
    this.onTap,
    this.showEditBadge = true,
  });

  @override
  Widget build(BuildContext context) {
    final initial =
        auth.displayName.isEmpty ? '?' : auth.displayName[0].toUpperCase();

    final avatar = Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: radius,
          backgroundColor: AppColors.teal,
          backgroundImage:
              auth.avatarBytes != null ? MemoryImage(auth.avatarBytes!) : null,
          child: auth.avatarBytes == null
              ? Text(
                  initial,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: radius * 0.8,
                    fontWeight: FontWeight.w800,
                  ),
                )
              : null,
        ),
        if (showEditBadge)
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                size: 14,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );

    if (onTap == null) return avatar;
    return GestureDetector(onTap: onTap, child: avatar);
  }
}

/// Menampilkan bottom sheet untuk memilih, mengambil, atau menghapus foto profil.
Future<void> showChangePhotoSheet(BuildContext context) async {
  final auth = context.read<AuthViewModel>();
  final picker = ImagePicker();

  Future<void> pick(ImageSource source) async {
    Navigator.of(context).pop();
    try {
      final file = await picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      await auth.setProfilePhoto(bytes);
      if (context.mounted) {
        showSnack(context, 'Foto profil berhasil diperbarui');
      }
    } catch (e) {
      if (context.mounted) {
        final msg = source == ImageSource.camera
            ? 'Kamera tidak tersedia di perangkat ini. Silakan pilih dari galeri.'
            : 'Gagal memuat foto: $e';
        showSnack(context, msg);
      }
    }
  }

  await showModalBottomSheet<void>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'Ubah Foto Profil',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.incomeBg,
                child: Icon(Icons.photo_library_outlined, color: AppColors.income),
              ),
              title: const Text('Pilih dari Galeri'),
              subtitle: const Text('Ambil foto dari penyimpanan perangkat'),
              onTap: () => pick(ImageSource.gallery),
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.expenseBg,
                child: Icon(Icons.camera_alt_outlined, color: AppColors.accent),
              ),
              title: const Text('Ambil dari Kamera'),
              subtitle: const Text('Ambil foto baru menggunakan kamera'),
              onTap: () => pick(ImageSource.camera),
            ),
            if (auth.avatarBytes != null)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.expense.withValues(alpha: 0.12),
                  child: const Icon(Icons.delete_outline, color: AppColors.expense),
                ),
                title: const Text(
                  'Hapus Foto Profil',
                  style: TextStyle(color: AppColors.expense),
                ),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await auth.removeProfilePhoto();
                  if (context.mounted) {
                    showSnack(context, 'Foto profil dihapus');
                  }
                },
              ),
          ],
        ),
      ),
    ),
  );
}

// =============================================================================
// 1. Halaman Informasi Personal
// =============================================================================

class InformasiPersonalPage extends StatefulWidget {
  const InformasiPersonalPage({super.key});

  @override
  State<InformasiPersonalPage> createState() => _InformasiPersonalPageState();
}

class _InformasiPersonalPageState extends State<InformasiPersonalPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _bio;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthViewModel>();
    _name = TextEditingController(text: auth.displayName);
    _phone = TextEditingController(text: auth.phone);
    _bio = TextEditingController(text: auth.bio);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    final err = await context.read<AuthViewModel>().updatePersonalInfo(
          name: _name.text,
          phone: _phone.text,
          bio: _bio.text,
        );
    if (!mounted) return;
    setState(() => _saving = false);

    if (err != null) {
      showSnack(context, err);
      return;
    }
    showSnack(context, 'Informasi personal berhasil disimpan');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Informasi Personal')),
      body: GlassBackground(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Column(
                children: [
                  ProfileAvatar(
                    auth: auth,
                    radius: 44,
                    onTap: () => showChangePhotoSheet(context),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => showChangePhotoSheet(context),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Ubah Foto Profil'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lengkap',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nama lengkap wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      initialValue: auth.email,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Alamat Email',
                        prefixIcon: Icon(Icons.email_outlined),
                        helperText: 'Email utama tidak dapat diubah di sini',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Nomor Telepon',
                        hintText: 'Contoh: 081234567890',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _bio,
                      maxLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Catatan / Bio Singkat',
                        hintText: 'Contoh: Mahasiswa, target menabung bulanan',
                        prefixIcon: Icon(Icons.notes_outlined),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _saving ? null : _save,
                        child: Text(_saving ? 'Menyimpan...' : 'Simpan Perubahan'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// 2. Halaman Notifikasi
// =============================================================================

class NotifikasiPage extends StatelessWidget {
  const NotifikasiPage({super.key});

  Future<void> _pickTime(BuildContext context, AuthViewModel auth) async {
    final parts = auth.reminderTime.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.first) ?? 20,
      minute: parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    final hh = picked.hour.toString().padLeft(2, '0');
    final mm = picked.minute.toString().padLeft(2, '0');
    await auth.updateNotifications(time: '$hh:$mm');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi')),
      body: GlassBackground(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  SwitchListTile(
                    value: auth.notifDailyReminder,
                    activeTrackColor: AppColors.primary,
                    secondary: const Icon(Icons.alarm_outlined),
                    title: const Text('Pengingat Harian'),
                    subtitle: const Text(
                      'Ingatkan untuk mencatat pemasukan & pengeluaran',
                    ),
                    onChanged: (v) =>
                        auth.updateNotifications(dailyReminder: v),
                  ),
                  if (auth.notifDailyReminder) ...[
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.schedule_outlined),
                      title: const Text('Waktu Pengingat'),
                      subtitle: Text('Setiap hari pukul ${auth.reminderTime}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _pickTime(context, auth),
                    ),
                  ],
                  const Divider(height: 1),
                  SwitchListTile(
                    value: auth.notifBudgetAlert,
                    activeTrackColor: AppColors.primary,
                    secondary: const Icon(Icons.warning_amber_outlined),
                    title: const Text('Peringatan Pengeluaran'),
                    subtitle: const Text(
                      'Beri tanda saat pengeluaran mendekati batas bulanan',
                    ),
                    onChanged: (v) => auth.updateNotifications(budgetAlert: v),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: auth.notifWeeklySummary,
                    activeTrackColor: AppColors.primary,
                    secondary: const Icon(Icons.bar_chart_outlined),
                    title: const Text('Ringkasan Mingguan'),
                    subtitle: const Text(
                      'Laporan singkat keuangan setiap akhir pekan',
                    ),
                    onChanged: (v) =>
                        auth.updateNotifications(weeklySummary: v),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: auth.notifSecurityAlert,
                    activeTrackColor: AppColors.primary,
                    secondary: const Icon(Icons.verified_user_outlined),
                    title: const Text('Peringatan Aktivitas Akun'),
                    subtitle: const Text(
                      'Info jika ada perubahan kata sandi atau sesi masuk',
                    ),
                    onChanged: (v) =>
                        auth.updateNotifications(securityAlert: v),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// 3. Halaman Pengaturan (Settings)
// =============================================================================

class PengaturanPage extends StatelessWidget {
  const PengaturanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: GlassBackground(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Text(
                      'Preferensi Aplikasi',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                  SwitchListTile(
                    value: auth.hideBalance,
                    activeTrackColor: AppColors.primary,
                    secondary: const Icon(Icons.visibility_off_outlined),
                    title: const Text('Sembunyikan Saldo di Beranda'),
                    subtitle: const Text(
                      'Samarkan nominal total saldo dengan tanda titik',
                    ),
                    onChanged: (v) =>
                        auth.updateSettings(hideBalanceValue: v),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: auth.confirmDelete,
                    activeTrackColor: AppColors.primary,
                    secondary: const Icon(Icons.delete_sweep_outlined),
                    title: const Text('Konfirmasi Sebelum Hapus'),
                    subtitle: const Text(
                      'Tampilkan dialog konfirmasi saat menghapus transaksi',
                    ),
                    onChanged: (v) =>
                        auth.updateSettings(confirmDeleteValue: v),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.swap_vert_rounded),
                    title: const Text('Jenis Transaksi Awal'),
                    subtitle: Text(
                      auth.defaultTrxType == 'expense'
                          ? 'Pengeluaran'
                          : 'Pemasukan',
                    ),
                    trailing: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: auth.defaultTrxType,
                        items: const [
                          DropdownMenuItem(
                            value: 'expense',
                            child: Text('Pengeluaran'),
                          ),
                          DropdownMenuItem(
                            value: 'income',
                            child: Text('Pemasukan'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            auth.updateSettings(defaultTrx: v);
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const AppCard(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Text(
                      'Wilayah & Format',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.language_outlined),
                    title: Text('Bahasa'),
                    trailing: Text(
                      'Bahasa Indonesia',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.payments_outlined),
                    title: Text('Mata Uang'),
                    trailing: Text(
                      'IDR (Rp)',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// 4. Halaman Keamanan & Privasi (Security & Privacy)
// =============================================================================

class KeamananPrivasiPage extends StatelessWidget {
  const KeamananPrivasiPage({super.key});

  Future<void> _showChangePasswordDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final passCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool obscure = true;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Ubah Kata Sandi'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: passCtrl,
                  obscureText: obscure,
                  decoration: InputDecoration(
                    labelText: 'Kata Sandi Baru',
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () => setState(() => obscure = !obscure),
                    ),
                  ),
                  validator: (v) => (v == null || v.length < 6)
                      ? 'Minimal 6 karakter'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: confirmCtrl,
                  obscureText: obscure,
                  decoration: const InputDecoration(
                    labelText: 'Konfirmasi Kata Sandi',
                  ),
                  validator: (v) => v != passCtrl.text
                      ? 'Kata sandi tidak cocok'
                      : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setState(() => saving = true);
                      final err = await context
                          .read<AuthViewModel>()
                          .changePassword(passCtrl.text);
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                      if (context.mounted) {
                        showSnack(
                          context,
                          err ?? 'Kata sandi berhasil diperbarui',
                        );
                      }
                    },
              child: Text(saving ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
    passCtrl.dispose();
    confirmCtrl.dispose();
  }

  Future<void> _showPinDialog(BuildContext context, AuthViewModel auth) async {
    final formKey = GlobalKey<FormState>();
    final pinCtrl = TextEditingController();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(auth.appPinEnabled ? 'Ubah PIN Aplikasi' : 'Buat PIN Aplikasi'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: pinCtrl,
            keyboardType: TextInputType.number,
            obscureText: true,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'PIN (4-6 digit angka)',
              prefixIcon: Icon(Icons.pin_outlined),
            ),
            validator: (v) => (v == null || v.length < 4)
                ? 'Masukkan 4 sampai 6 digit angka'
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              await auth.setAppPin(pinCtrl.text);
              if (ctx.mounted) Navigator.pop(ctx, true);
            },
            child: const Text('Aktifkan'),
          ),
        ],
      ),
    );
    pinCtrl.dispose();

    if (saved == true && context.mounted) {
      showSnack(context, 'PIN aplikasi berhasil disimpan');
    }
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kebijakan Privasi'),
        content: const Text(
          'Data catatan keuangan Anda disimpan secara aman menggunakan '
          'autentikasi dan Row Level Security (RLS) di Supabase sehingga hanya '
          'akun Anda yang dapat mengaksesnya.\n\n'
          'Foto profil dan preferensi aplikasi disimpan secara lokal pada '
          'perangkat Anda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Keamanan & Privasi')),
      body: GlassBackground(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Text(
                      'Keamanan Akun',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.lock_reset_outlined),
                    title: const Text('Ubah Kata Sandi'),
                    subtitle: const Text('Perbarui kata sandi akun Anda'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showChangePasswordDialog(context),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: auth.appPinEnabled,
                    activeTrackColor: AppColors.primary,
                    secondary: const Icon(Icons.pin_outlined),
                    title: const Text('Kunci PIN Aplikasi'),
                    subtitle: Text(
                      auth.appPinEnabled
                          ? 'PIN keamanan sedang aktif'
                          : 'Tambahkan PIN untuk keamanan ekstra',
                    ),
                    onChanged: (v) async {
                      if (v) {
                        await _showPinDialog(context, auth);
                      } else {
                        await auth.setAppPin(null);
                        if (context.mounted) {
                          showSnack(context, 'Kunci PIN dinonaktifkan');
                        }
                      }
                    },
                  ),
                  if (auth.appPinEnabled) ...[
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.edit_outlined),
                      title: const Text('Ubah PIN Aplikasi'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showPinDialog(context, auth),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Text(
                      'Privasi',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                  SwitchListTile(
                    value: auth.hideBalance,
                    activeTrackColor: AppColors.primary,
                    secondary: const Icon(Icons.visibility_off_outlined),
                    title: const Text('Samarkan Nominal Saldo'),
                    subtitle: const Text(
                      'Lindungi nominal saldo agar tidak terlihat orang sekitar',
                    ),
                    onChanged: (v) =>
                        auth.updateSettings(hideBalanceValue: v),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.policy_outlined),
                    title: const Text('Kebijakan Privasi'),
                    subtitle: const Text('Cara kami menjaga data keuangan Anda'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showPrivacyPolicy(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
