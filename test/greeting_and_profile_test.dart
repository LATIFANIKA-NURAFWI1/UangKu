import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uangku/core/format.dart';
import 'package:uangku/models/category_model.dart';
import 'package:uangku/models/transaction_model.dart';
import 'package:uangku/viewmodels/auth_viewmodel.dart';
import 'package:uangku/viewmodels/finance_viewmodel.dart';
import 'package:uangku/views/dashboard_page.dart';
import 'package:uangku/views/profile_page.dart';
import 'package:uangku/views/widgets/common_widgets.dart';

class _FakeAuthViewModel extends AuthViewModel {
  String _fakeName = 'Latifa';
  final String _fakeEmail = 'latifa@example.com';
  String _fakePhone = '08123456789';
  String _fakeBio = 'Catatan keuangan';
  Uint8List? _fakeAvatar;

  @override
  String get displayName => _fakeName;

  @override
  String get email => _fakeEmail;

  @override
  String get phone => _fakePhone;

  @override
  String get bio => _fakeBio;

  @override
  Uint8List? get avatarBytes => _fakeAvatar;

  @override
  Future<void> setProfilePhoto(Uint8List bytes) async {
    _fakeAvatar = bytes;
    notifyListeners();
  }

  @override
  Future<void> removeProfilePhoto() async {
    _fakeAvatar = null;
    notifyListeners();
  }

  @override
  Future<String?> updatePersonalInfo({
    required String name,
    required String phone,
    required String bio,
  }) async {
    _fakeName = name;
    _fakePhone = phone;
    _fakeBio = bio;
    notifyListeners();
    return null;
  }
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await initializeDateFormatting('id_ID');
  });
  group('greetingForTime', () {
    test('returns greeting matching time of day', () {
      expect(greetingForTime(DateTime(2026, 1, 1, 5, 0)), 'Good Morning');
      expect(greetingForTime(DateTime(2026, 1, 1, 11, 59)), 'Good Morning');
      expect(greetingForTime(DateTime(2026, 1, 1, 12, 0)), 'Good Afternoon');
      expect(greetingForTime(DateTime(2026, 1, 1, 16, 59)), 'Good Afternoon');
      expect(greetingForTime(DateTime(2026, 1, 1, 17, 0)), 'Good Evening');
      expect(greetingForTime(DateTime(2026, 1, 1, 20, 59)), 'Good Evening');
      expect(greetingForTime(DateTime(2026, 1, 1, 21, 0)), 'Good Night');
      expect(greetingForTime(DateTime(2026, 1, 1, 3, 0)), 'Good Night');
    });
  });

  group('DashboardPage & ProfilePage UI', () {
    Widget wrapWithProviders(Widget child, {AuthViewModel? auth}) {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthViewModel>.value(
            value: auth ?? _FakeAuthViewModel(),
          ),
          ChangeNotifierProvider<FinanceViewModel>(
            create: (_) => FinanceViewModel(),
          ),
        ],
        child: MaterialApp(home: child),
      );
    }

    testWidgets('DashboardPage displays time greeting and user name', (
      tester,
    ) async {
      await tester.pumpWidget(wrapWithProviders(const DashboardPage()));
      final expectedGreeting = '${greetingForTime()},';
      expect(find.text(expectedGreeting), findsOneWidget);
      expect(find.text('Latifa'), findsOneWidget);
      expect(find.text('Halo, Latifa'), findsNothing);
    });

    testWidgets('ProfilePage displays Indonesian menus and photo change action', (
      tester,
    ) async {
      await tester.pumpWidget(wrapWithProviders(const ProfilePage()));
      expect(find.text('Informasi Personal'), findsOneWidget);
      expect(find.text('Notifikasi'), findsOneWidget);
      expect(find.text('Pengaturan'), findsOneWidget);
      expect(find.text('Keamanan & Privasi'), findsOneWidget);
      expect(find.text('Ringkasan Akun'), findsNothing);
      expect(find.text('Tentang UangKU'), findsNothing);
      expect(find.byTooltip('Ubah Foto Profil'), findsOneWidget);

      await tester.tap(find.byTooltip('Ubah Foto Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Ubah Foto Profil'), findsOneWidget);
      expect(find.text('Pilih dari Galeri'), findsOneWidget);
      expect(find.text('Ambil dari Kamera'), findsOneWidget);
    });

    testWidgets('ProfilePage opens each Indonesian menu page', (tester) async {
      await tester.pumpWidget(wrapWithProviders(const ProfilePage()));

      await tester.tap(find.text('Informasi Personal'));
      await tester.pumpAndSettle();
      expect(find.text('Nama Lengkap'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Notifikasi'));
      await tester.pumpAndSettle();
      expect(find.text('Pengingat Harian'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();
      expect(find.text('Sembunyikan Saldo di Beranda'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Keamanan & Privasi'));
      await tester.pumpAndSettle();
      expect(find.text('Ubah Kata Sandi'), findsOneWidget);
      expect(find.text('Kunci PIN Aplikasi'), findsOneWidget);
    });

    testWidgets(
      'TransactionTile shows category+note on left and larger amount+date on right',
      (tester) async {
        final date = DateTime(2026, 12, 11);
        final trx = TransactionModel(
          id: 't1',
          categoryId: 'c1',
          type: 'expense',
          amount: 25000,
          note: 'Makan siang',
          date: date,
        );
        const cat = CategoryModel(
          id: 'c1',
          name: 'Makan & Minum',
          type: 'expense',
          icon: 'restaurant',
          color: 0xFFEF6C00,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: TransactionTile(trx: trx, category: cat),
            ),
          ),
        );

        final catFinder = find.text('Makan & Minum');
        final noteFinder = find.text('Makan siang');
        final amountFinder = find.text('-${Fmt.rupiah(25000)}');
        final dateFinder = find.text(Fmt.date(date));

        expect(catFinder, findsOneWidget);
        expect(noteFinder, findsOneWidget);
        expect(amountFinder, findsOneWidget);
        expect(dateFinder, findsOneWidget);

        final amountWidget = tester.widget<Text>(amountFinder);
        expect(amountWidget.style?.fontSize, 17);

        // Kiri: kategori di atas catatan; Kanan: nominal di atas tanggal.
        expect(
          tester.getTopLeft(catFinder).dy,
          lessThan(tester.getTopLeft(noteFinder).dy),
        );
        expect(
          tester.getTopLeft(amountFinder).dy,
          lessThan(tester.getTopLeft(dateFinder).dy),
        );
        expect(
          tester.getTopRight(catFinder).dx,
          lessThan(tester.getTopLeft(amountFinder).dx),
        );
      },
    );
  });
}
