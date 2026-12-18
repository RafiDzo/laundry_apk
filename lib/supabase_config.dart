/// Konfigurasi Supabase & Login Google.
/// Nilai di sini memang publik (anon/publishable key); keamanan data dijaga RLS.
class SupabaseConfig {
  static const String url = 'https://kyggdszeuinfldjvfkqa.supabase.co';
  static const String anonKey =
      'sb_publishable_ujkYnRBZ8BQ5F0WsgToBvw_XA5X5RwR';

  /// OAuth client tipe **Android** (package `com.washora.app` + SHA-1).
  /// Tidak dipakai di kode: Android mencocokkannya otomatis dari package & SHA-1.
  /// Disimpan sebagai catatan saja.
  static const String googleClientId =
      '194015664069-9g9ou1r009hgio1deosvon71ebtodddr.apps.googleusercontent.com';

  /// OAuth client tipe **Web application** dari Google Cloud Console → Credentials.
  /// Wajib sama dengan "Client IDs" di Supabase → Authentication → Providers → Google.
  /// ID token Google diterbitkan untuk client ini, lalu diverifikasi Supabase.
  static const String googleServerClientId =
      'YOUR_WEB_CLIENT_ID.apps.googleusercontent.com';

  static bool get isGoogleConfigured =>
      googleServerClientId.endsWith('.apps.googleusercontent.com') &&
      !googleServerClientId.startsWith('YOUR_');
}
