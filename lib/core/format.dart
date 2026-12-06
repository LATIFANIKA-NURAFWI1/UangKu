import 'package:intl/intl.dart';

class Fmt {
  static final NumberFormat _rp = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String rupiah(num v) => _rp.format(v);

  static String date(DateTime d) => DateFormat('d MMM yyyy', 'id_ID').format(d);

  static String shortDate(DateTime d) => DateFormat('d/M/yy', 'id_ID').format(d);

  static String month(DateTime d) => DateFormat('MMMM yyyy', 'id_ID').format(d);

  /// Format untuk dikirim ke kolom `date` di Postgres.
  static String sqlDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
}
