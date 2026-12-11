import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'profile_menus_page.dart';
import 'widgets/common_widgets.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _logout(BuildContext context) async {
    final auth = context.read<AuthViewModel>();
    final ok = await confirmDialog(
      context,
      title: 'Keluar dari akun?',
      message: 'Kamu bisa masuk lagi kapan saja.',
      confirmText: 'Keluar',
    );
    if (!ok) return;
    await auth.signOut();
  }

  void _openPage(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: GlassBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
          children: [
            AppCard(
              child: Row(
                children: [
                  ProfileAvatar(
                    auth: auth,
                    radius: 34,
                    onTap: () => showChangePhotoSheet(context),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          auth.displayName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          auth.email,
                          style: TextStyle(color: Colors.grey.shade600),
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (auth.bio.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            auth.bio,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Ubah Foto Profil',
                    onPressed: () => showChangePhotoSheet(context),
                    icon: const Icon(Icons.photo_camera_outlined),
                  ),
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
                      'Menu Akun',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  _ProfileMenuTile(
                    icon: Icons.person_outline_rounded,
                    color: AppColors.primary,
                    title: 'Informasi Personal',
                    subtitle: 'Nama, foto profil, telepon, dan bio',
                    onTap: () =>
                        _openPage(context, const InformasiPersonalPage()),
                  ),
                  const Divider(height: 1, indent: 64),
                  _ProfileMenuTile(
                    icon: Icons.notifications_none_rounded,
                    color: AppColors.accent,
                    title: 'Notifikasi',
                    subtitle: 'Pengingat harian dan peringatan anggaran',
                    onTap: () => _openPage(context, const NotifikasiPage()),
                  ),
                  const Divider(height: 1, indent: 64),
                  _ProfileMenuTile(
                    icon: Icons.settings_outlined,
                    color: const Color(0xFF5C8D89),
                    title: 'Pengaturan',
                    subtitle: 'Tampilan saldo dan preferensi transaksi',
                    onTap: () => _openPage(context, const PengaturanPage()),
                  ),
                  const Divider(height: 1, indent: 64),
                  _ProfileMenuTile(
                    icon: Icons.shield_outlined,
                    color: const Color(0xFF3E6B89),
                    title: 'Keamanan & Privasi',
                    subtitle: 'Ubah kata sandi, kunci PIN, dan privasi',
                    onTap: () =>
                        _openPage(context, const KeamananPrivasiPage()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => _logout(context),
              icon: const Icon(Icons.logout, color: AppColors.expense),
              label: const Text(
                'Keluar',
                style: TextStyle(color: AppColors.expense),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                side: const BorderSide(color: AppColors.expense),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileMenuTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: color.withValues(alpha: 0.14),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
    );
  }
}
