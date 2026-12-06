/// Supabase Dashboard > Project Settings > API
class AppConfig {
  static const String supabaseUrl = 'https://ixpnzockusmpcejngnhg.supabase.co';
  static const String supabaseAnonKey = 'sb_publishable_8--6-BU4Wgo2gOGMZ0vD1A_dDNTIo6P';

    static bool get isConfigured =>
      supabaseUrl.startsWith('https://') &&
      !supabaseUrl.contains('GANTI') &&
      supabaseAnonKey.isNotEmpty &&
      !supabaseAnonKey.contains('GANTI');
}

