# Penjelasan Kode UangKU (Bahan Ujian Lisan)

Dokumen ini merangkum arsitektur, alur data, fungsi tiap file, cara kerja Supabase, serta latihan tanya-jawab untuk ujian lisan mata kuliah Pemrograman Mobile.

---

## 1. Gambaran Arsitektur MVVM dan Alasan Memilihnya

Project **UangKU** menggunakan pola arsitektur **MVVM (Model - View - ViewModel)** yang dipadukan dengan package **Provider** (`ChangeNotifier`) dan satu lapisan **Service**:

- **Model (`lib/models/`)**: Representasi struktur data aplikasi (`CategoryModel`, `TransactionModel`) dan konversi dari JSON/Map database ke objek Dart (`fromMap`).
- **View (`lib/views/`)**: Antarmuka pengguna (UI) yang hanya bertugas menampilkan state dan mengirim aksi pengguna ke ViewModel. View tidak memanggil query database secara langsung.
- **ViewModel (`lib/viewmodels/`)**: Pengelola state dan logika bisnis (`AuthViewModel`, `FinanceViewModel`). Keduanya mewarisi `ChangeNotifier` sehingga bisa memberi tahu View agar melakukan rebuild saat data berubah lewat `notifyListeners()`.
- **Service (`lib/services/supabase_service.dart`)**: Satu-satunya kelas yang berkomunikasi langsung dengan tabel database Supabase (`categories` dan `transactions`).

**Alasan memilih MVVM + Provider:**
1. **Pemisahan tanggung jawab (Separation of Concerns)**: Kode UI tidak tercampur dengan query database atau perhitungan saldo/statistik.
2. **Mudah dipelihara dan diuji**: Jika ada perubahan skema query Supabase, cukup ubah `SupabaseService` tanpa menyentuh halaman UI.
3. **Reaktif dan sederhana**: `Provider` + `ChangeNotifier` adalah solusi state management resmi yang ringan, mudah dijelaskan, dan langsung terintegrasi dengan widget tree Flutter (`context.watch` / `context.read`).

---

## 2. Alur Data Fitur "Tambah Transaksi"

Berikut perjalanan data dari saat pengguna menekan tombol sampai UI ter-update:

1. **View (`MainShell` -> `TransactionFormPage`)**:
   - Pengguna menekan tombol `+ Transaksi` di `MainShell`, yang membuka `TransactionFormPage`.
   - Pengguna memilih jenis (`expense` / `income`), mengisi nominal, memilih kategori, tanggal, dan catatan, lalu menekan tombol **Simpan**.
   - `_save()` memvalidasi form (`_formKey.currentState!.validate()`), lalu memanggil `context.read<FinanceViewModel>().addTransaction(...)`.
2. **ViewModel (`FinanceViewModel`)**:
   - Method `addTransaction(...)` meneruskan parameter ke `_svc.addTransaction(...)` di dalam blok `try-catch`.
3. **Service (`SupabaseService`)**:
   - `addTransaction(...)` memanggil `_c.from('transactions').insert({...})` dengan menyertakan `user_id` dari `_c.auth.currentUser!.id` dan tanggal berformat `yyyy-MM-dd` (`Fmt.sqlDate(date)`).
4. **Supabase (Database & RLS)**:
   - PostgREST menerima permintaan `INSERT`, mengecek kebijakan RLS (`auth.uid() = user_id`), lalu menyimpan baris baru ke tabel `public.transactions`.
5. **Kembali ke ViewModel (`refresh()` -> `notifyListeners()`)**:
   - Setelah `insert` berhasil, `FinanceViewModel.addTransaction()` memanggil `await refresh()`.
   - `refresh()` mengambil daftar kategori dan transaksi terbaru dari `SupabaseService`, memperbarui `categories` dan `transactions`, lalu memanggil `notifyListeners()`.
   - *(Selain itu, jika ada perubahan dari perangkat lain, listener Realtime di `_subscribe()` juga memicu `refresh()` secara otomatis.)*
6. **Kembali ke View**:
   - `TransactionFormPage` menutup halaman (`Navigator.of(context).pop()`).
   - `DashboardPage` dan `HistoryPage` yang memanggil `context.watch<FinanceViewModel>()` otomatis melakukan rebuild dengan saldo, grafik pie, dan daftar transaksi terbaru.

---

## 3. Penjelasan Singkat Tiap File di `lib/`

### Root
- **`lib/main.dart`**: Titik masuk aplikasi yang menginisialisasi format tanggal Indonesia (`id_ID`) dan `Supabase.initialize(...)`. Membungkus aplikasi dengan `MultiProvider` (`AuthViewModel`, `FinanceViewModel`) dan menggunakan `AuthGate` (`StreamBuilder<AuthState>`) untuk mengarahkan ke `LoginPage` atau `MainShell`.

### `lib/core/`
- **`lib/core/app_config.dart`**: Menyimpan konfigurasi koneksi Supabase (URL project dan key publik) serta getter `isConfigured` untuk memastikan kredensial sudah diisi sebelum aplikasi berjalan.
- **`lib/core/theme.dart`**: Mendefinisikan palet warna aplikasi (`AppColors` bertema biru-teal) dan `buildTheme()` untuk tema Material 3 (`AppBar`, `InputDecoration`, `FilledButton`, `NavigationBar`, `FloatingActionButton`).
- **`lib/core/format.dart`**: Menyediakan helper `Fmt` untuk memformat angka ke mata uang Rupiah (`Rp `) serta memformat tanggal ke format lokal Indonesia dan format SQL (`yyyy-MM-dd`).
- **`lib/core/icon_map.dart`**: Memetakan nama ikon bertipe `String` yang disimpan di database ke `IconData` Material (`AppIcons.byKey(...)`).

### `lib/models/`
- **`lib/models/category_model.dart`**: Model data kategori (`id`, `name`, `type`, `icon`, `color`) lengkap dengan `CategoryModel.fromMap` untuk parsing JSON Supabase dan getter pembantu (`colorValue`, `iconData`, `isExpense`).
- **`lib/models/transaction_model.dart`**: Model data transaksi (`id`, `categoryId`, `type`, `amount`, `note`, `date`) dengan `TransactionModel.fromMap` untuk konversi data dari Supabase.

### `lib/services/`
- **`lib/services/supabase_service.dart`**: Satu-satunya lapisan akses database yang menjalankan query CRUD untuk `categories` dan `transactions`, serta `seedDefaultCategories()` untuk mengisi kategori bawaan pengguna baru.

### `lib/viewmodels/`
- **`lib/viewmodels/auth_viewmodel.dart`**: Mengelola proses autentikasi (`signIn`, `signUp`, `signOut`), state `loading`/`error`/`info`, serta getter informasi user (`email`, `displayName`).
- **`lib/viewmodels/finance_viewmodel.dart`**: Menyimpan daftar `categories` dan `transactions`, menghitung ringkasan saldo/pemasukan/pengeluaran bulanan, mengelola langganan Realtime (`_subscribe()`), serta menyediakan method CRUD untuk View.

### `lib/views/`
- **`lib/views/login_page.dart`**: Halaman masuk dan buat akun dalam satu form yang bisa beralih mode, lengkap dengan validasi email/password dan tampilan indikator loading/error.
- **`lib/views/main_shell.dart`**: Kerangka navigasi utama setelah login yang berisi 4 tab (`IndexedStack` + `NavigationBar`) dan `FloatingActionButton` untuk membuka form tambah transaksi. Memulai (`start()`) dan menghentikan (`stop()`) `FinanceViewModel` sesuai lifecycle halaman.
- **`lib/views/dashboard_page.dart`**: Halaman beranda yang menampilkan kartu total saldo, pengalih bulan, ringkasan pemasukan/pengeluaran bulan terpilih, grafik pie pengeluaran per kategori (`fl_chart`), dan 5 transaksi terbaru.
- **`lib/views/history_page.dart`**: Halaman riwayat transaksi dengan filter jenis (semua/masuk/keluar), dropdown kategori, pemilih rentang tanggal, ringkasan total hasil filter, serta pengelompokan daftar per tanggal.
- **`lib/views/transaction_form_page.dart`**: Halaman form untuk menambah atau mengedit transaksi (jenis, nominal, kategori sesuai jenis, tanggal, catatan) serta tombol hapus jika dalam mode edit.
- **`lib/views/category_page.dart`**: Halaman manajemen kategori yang dipisah menjadi dua tab (`Pengeluaran` dan `Pemasukan`) beserta dialog `CategoryDialog` untuk memilih nama, ikon, dan warna.
- **`lib/views/profile_page.dart`**: Halaman profil yang menampilkan inisial avatar, nama, email, ringkasan jumlah transaksi/kategori, info aplikasi, dan tombol keluar dengan dialog konfirmasi.
- **`lib/views/widgets/common_widgets.dart`**: Kumpulan widget dan helper UI yang dipakai ulang di banyak halaman (`AppCard`, `EmptyState`, `ErrorBanner`, `TransactionTile`, `confirmDialog`, `showSnack`, `deleteTransactionFlow`).

---

## 4. Cara Kerja Supabase di Project Ini

1. **Auth (Autentikasi)**:
   - Menggunakan `Supabase.instance.client.auth` (GoTrue) dengan metode email & password (`signInWithPassword`, `signUp`, `signOut`).
   - `AuthGate` di `main.dart` mendengarkan stream `auth.onAuthStateChange`. Begitu session tersedia, pengguna otomatis masuk ke `MainShell`; saat logout (`session == null`), otomatis kembali ke `LoginPage`.
2. **Tabel Database (`supabase/schema.sql`)**:
   - `public.categories`: menyimpan kategori milik user (`id`, `user_id`, `name`, `type`, `icon`, `color`, `created_at`).
   - `public.transactions`: menyimpan transaksi milik user (`id`, `user_id`, `category_id` berelasi ke `categories.id` dengan `on delete set null`, `type`, `amount`, `note`, `trx_date`, `created_at`).
3. **RLS (Row Level Security)**:
   - Kedua tabel mengaktifkan `enable row level security` dengan policy `using (auth.uid() = user_id)` dan `with check (auth.uid() = user_id)` untuk role `authenticated`.
   - Artinya, meskipun query `select()` tidak menulis `.eq('user_id', ...)` secara manual di `SupabaseService`, PostgreSQL otomatis membatasi agar setiap user hanya bisa membaca dan mengubah datanya sendiri.
4. **Realtime**:
   - Di `schema.sql`, kedua tabel dimasukkan ke publikasi `supabase_realtime` (`alter publication supabase_realtime add table public.categories, public.transactions;`).
   - Di `FinanceViewModel._subscribe()`, aplikasi membuka channel `uangku-changes` dengan `onPostgresChanges` pada tabel `transactions` dan `categories`. Setiap ada perubahan (`INSERT`, `UPDATE`, `DELETE`) dari device lain, callback langsung memanggil `refresh()` sehingga kedua perangkat tetap sinkron.

---

## 5. 15 Pertanyaan yang Mungkin Ditanyakan Dosen & Jawaban Singkat

1. **Mengapa memilih arsitektur MVVM dibandingkan menaruh query Supabase langsung di `StatefulWidget`?**
   Agar logika UI terpisah dari logika bisnis dan akses database, sehingga kode lebih rapi, tidak duplikatif, dan mudah dijelaskan atau diubah per lapisannya.
2. **Apa bedanya `context.watch<T>()` dan `context.read<T>()` pada Provider?**
   `context.watch` dipakai di dalam `build()` agar widget ikut rebuild saat `notifyListeners()` dipanggil, sedangkan `context.read` dipakai di callback/event (seperti `onPressed`) hanya untuk memanggil method tanpa berlangganan rebuild.
3. **Bagaimana cara aplikasi menentukan harus menampilkan `LoginPage` atau `MainShell` saat pertama dibuka?**
   Melalui widget `AuthGate` di `main.dart` yang menggunakan `StreamBuilder` pada `auth.onAuthStateChange`; jika `session == null` tampil `LoginPage`, jika ada session tampil `MainShell`.
4. **Mengapa `MainShell` memakai `IndexedStack` untuk 4 tab navigasi?**
   Agar state setiap tab (seperti posisi scroll atau filter di `HistoryPage`) tetap terjaga saat berpindah tab dan tidak dibuat ulang dari awal.
5. **Kapan `FinanceViewModel.start()` dan `stop()` dipanggil?**
   `start()` dipanggil di `MainShell.initState` lewat `addPostFrameCallback` setelah login, sedangkan `stop()` dipanggil di `MainShell.dispose` saat logout untuk menutup channel Realtime dan membersihkan state.
6. **Bagaimana aplikasi memastikan user baru langsung punya kategori bawaan?**
   Di `FinanceViewModel.start()`, setelah `refresh()` pertama selesai dan `categories.isEmpty`, aplikasi memanggil `SupabaseService.seedDefaultCategories()` lalu `refresh()` lagi.
7. **Mengapa `SupabaseService.fetchTransactions()` tidak memakai `.eq('user_id', _uid)` saat `select()`?**
   Karena tabel di Supabase sudah mengaktifkan **Row Level Security (RLS)** dengan aturan `auth.uid() = user_id`, sehingga database otomatis menyaring data milik user yang sedang login.
8. **Apa yang terjadi pada transaksi jika kategorinya dihapus oleh user?**
   Pada `supabase/schema.sql`, kolom `category_id` memakai `on delete set null`. Jadi transaksi tidak ikut terhapus, melainkan `category_id` menjadi `null` dan di UI tampil sebagai `"Tanpa kategori"`.
9. **Bagaimana fitur sinkronisasi Realtime antar 2 device bekerja?**
   Kedua tabel terdaftar di `supabase_realtime`, dan `FinanceViewModel._subscribe()` mendengarkan `onPostgresChanges`. Saat device A mengubah data, Supabase mengirim event ke device B yang otomatis memanggil `refresh()`.
10. **Mengapa di `CategoryModel` warna disimpan sebagai `int` dan ikon sebagai `String`?**
    Karena database PostgreSQL tidak mengenal tipe `Color` atau `IconData` milik Flutter; tipe `bigint` (ARGB integer) dan `text` (nama kunci di `AppIcons.all`) mudah disimpan dan dipetakan kembali di Dart.
11. **Bagaimana perhitungan "Total Saldo" berbeda dari "Pemasukan/Pengeluaran" di kartu ringkasan?**
    `totalBalance` dihitung dari seluruh transaksi sepanjang waktu (`totalIncome - totalExpense`), sedangkan `monthIncome`, `monthExpense`, dan grafik pie hanya menghitung transaksi pada `selectedMonth`.
12. **Mengapa `TransactionFormPage` mengosongkan `_categoryId = null` saat user mengganti jenis transaksi?**
    Karena kategori pengeluaran dan pemasukan berbeda; jika tidak di-reset, `DropdownButtonFormField` akan memegang ID kategori yang tidak ada di daftar `items` jenis yang baru dan bisa menyebabkan error.
13. **Bagaimana cara mencegah error `setState()` atau `ScaffoldMessenger` setelah `await`?**
    Dengan memeriksa `if (!mounted) return;` (atau `if (!context.mounted) return;`) setelah proses `await` selesai sebelum memanggil `setState`, `Navigator`, atau `showSnack`.
14. **Bagaimana cara mencegah user lain mengakses atau memalsukan `user_id` lewat API?**
    Policy RLS di `schema.sql` menggunakan `with check (auth.uid() = user_id)` sehingga Supabase menolak `INSERT` atau `UPDATE` jika `user_id` tidak cocok dengan token JWT pengguna yang login.
15. **Bagaimana cara kerja `DateFormat` dan format Rupiah di aplikasi ini?**
    `main()` memanggil `initializeDateFormatting('id_ID')`, lalu class `Fmt` di `lib/core/format.dart` memakai `NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)` untuk Rupiah dan `DateFormat(..., 'id_ID')` untuk tanggal.
