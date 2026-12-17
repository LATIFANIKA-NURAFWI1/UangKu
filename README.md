# UangKU

**UangKU** adalah aplikasi pencatat keuangan pribadi (uang masuk dan uang keluar) berbasis **Flutter** dan **Supabase** dengan arsitektur **MVVM + Provider** serta desain antarmuka **Pastel Glassmorphism**.

Aplikasi ini dibuat sebagai proyek akhir Mata Kuliah Pemrograman Mobile, Program Studi Informatika, Fakultas Teknik, Universitas Jenderal Soedirman.

---

## Fitur Utama

- **Autentikasi Pengguna**: Registrasi, login, dan logout menggunakan Supabase Auth.
- **Beranda (Dashboard)**: Menampilkan sapaan pengguna, kartu **Total Saldo**, pemilih bulan, ringkasan **Pemasukan & Pengeluaran** bulanan, **grafik donat** pengeluaran per kategori, dan daftar 5 transaksi terbaru.
- **Catat Transaksi (CRUD)**: Tambah, edit, dan hapus transaksi pemasukan/pengeluaran lengkap dengan kategori, nominal, catatan, dan tanggal.
- **Riwayat & Filter**: Filter transaksi berdasarkan tipe (*Semua*, *Pemasukan*, *Pengeluaran*), kategori, dan rentang tanggal, lengkap dengan total pemasukan/pengeluaran hasil filter.
- **Manajemen Kategori**: Kelola kategori pengeluaran & pemasukan kustom dengan pilihan ikon dan warna, serta 12 kategori bawaan otomatis untuk pengguna baru.
- **Profil & Keamanan Akun**: Ubah foto profil, edit informasi personal (nama, telepon, bio), pengaturan notifikasi & preferensi aplikasi, ubah password, serta PIN keamanan aplikasi.
- **Sinkronisasi Real-time**: Data transaksi dan kategori otomatis tersinkronisasi antar perangkat menggunakan Supabase Realtime & Row Level Security (RLS).

---

## Tampilan Aplikasi

| Beranda (Dashboard) | Riwayat (Semua) | Riwayat (Pemasukan) | Filter Rentang Tanggal |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/dashboard.jpg" width="200" alt="Beranda" /> | <img src="docs/screenshots/history_all.jpg" width="200" alt="Riwayat Semua" /> | <img src="docs/screenshots/history_income.jpg" width="200" alt="Riwayat Pemasukan" /> | <img src="docs/screenshots/date_range.jpg" width="200" alt="Filter Rentang Tanggal" /> |

| Kategori | Tambah Kategori | Edit Kategori | Hapus Kategori |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/category.jpg" width="200" alt="Kategori" /> | <img src="docs/screenshots/category_add.jpg" width="200" alt="Tambah Kategori" /> | <img src="docs/screenshots/category_edit.jpg" width="200" alt="Edit Kategori" /> | <img src="docs/screenshots/category_delete.jpg" width="200" alt="Hapus Kategori" /> |

| Profil | Ubah Foto Profil | Informasi Personal |
| :---: | :---: | :---: |
| <img src="docs/screenshots/profile.jpg" width="200" alt="Profil" /> | <img src="docs/screenshots/profile_photo.jpg" width="200" alt="Ubah Foto Profil" /> | <img src="docs/screenshots/personal_info.jpg" width="200" alt="Informasi Personal" /> |

---

## Teknologi yang Digunakan

- **Framework & Bahasa**: Flutter (Material 3) & Dart (`>=3.3.0 <4.0.0`)
- **Arsitektur & State Management**: MVVM + `provider` (`^6.1.2`)
- **Backend & Database**: `supabase_flutter` (`^2.5.0`) — Auth, PostgreSQL, RLS, Realtime
- **Grafik**: `fl_chart` (`^0.68.0`)
- **Penyimpanan Lokal & Media**: `shared_preferences` (`^2.5.6`), `image_picker` (`^1.2.4`)
- **Lokalisasi & Format**: `flutter_localizations`, `intl`

---

## Cara Setup

1. **Clone repository**
   ```bash
   git clone https://github.com/LATIFANIKA-NURAFWI1/UangKu.git
   cd UangKu
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Siapkan Supabase** *(lewati jika sudah menggunakan project Supabase yang ada di `lib/core/app_config.dart`)*
   - Buat project baru di [Supabase](https://supabase.com).
   - Buka **SQL Editor > New query**, lalu jalankan seluruh isi file `supabase/schema.sql`.
   - Buka **Authentication > Providers > Email**, lalu nonaktifkan **Confirm email** (opsional, agar pengguna baru bisa langsung login setelah mendaftar).
   - Buka **Project Settings > API**, salin **Project URL** dan **anon/publishable key** ke `lib/core/app_config.dart`.

4. **Pastikan izin internet Android aktif**
   Pastikan `android/app/src/main/AndroidManifest.xml` memiliki izin berikut di atas tag `<application>`:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```

---

## Cara Menjalankan Aplikasi

Pastikan berada di folder `UangKu`, lalu jalankan sesuai target perangkat:

- **Android (HP / Emulator)**
  ```bash
  flutter run
  ```
- **Web (Chrome / Edge)**
  ```bash
  flutter run -d chrome
  ```
- **Windows Desktop**
  ```bash
  flutter run -d windows
  ```

Untuk membuat file APK release Android:
```bash
flutter build apk --release
```

---

## Struktur Proyek (`lib/`)

```text
lib/
├── core/
│   ├── app_config.dart          # Konfigurasi URL & Key Supabase
│   ├── format.dart              # Formatter Rupiah, tanggal, dan bulan
│   ├── icon_map.dart            # Pemetaan key ikon ke IconData
│   └── theme.dart               # Tema Material 3 & palet Pastel Glassmorphism
├── models/
│   ├── category_model.dart      # Model data kategori
│   └── transaction_model.dart   # Model data transaksi
├── services/
│   └── supabase_service.dart    # Query CRUD ke Supabase (categories & transactions)
├── viewmodels/
│   ├── auth_viewmodel.dart      # State autentikasi, profil, preferensi & PIN
│   └── finance_viewmodel.dart   # State transaksi, kategori, kalkulasi & realtime
├── views/
│   ├── widgets/
│   │   └── common_widgets.dart  # GlassBackground, AppCard, TransactionTile, dialog
│   ├── category_page.dart       # Halaman manajemen kategori
│   ├── dashboard_page.dart      # Halaman beranda & grafik donat
│   ├── history_page.dart        # Halaman riwayat & filter transaksi
│   ├── login_page.dart          # Halaman masuk & daftar akun
│   ├── main_shell.dart          # Kerangka navigasi 4 tab & tombol + Transaksi
│   ├── profile_menus_page.dart  # Sub-halaman profil (Info Personal, Notifikasi, Pengaturan, Keamanan)
│   ├── profile_page.dart        # Halaman profil pengguna
│   └── transaction_form_page.dart # Form tambah/edit/hapus transaksi
└── main.dart                    # Entry point, inisialisasi Supabase & AuthGate
```

---

## Link Video Demo

- **YouTube Demo Aplikasi**: [Tambahkan Link Video Demo di Sini](https://youtube.com/)
