import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Kelas konfigurasi terpusat aplikasi.
///
/// Membaca konfigurasi dari file `.env.example` (dan override dari `--dart-define`
/// saat build produksi). Dengan pemisahan ini, alamat server pusat (Laravel / Go)
/// dapat diganti tanpa mengubah logika bisnis aplikasi.
class AppConfig {
  const AppConfig._();

  static const String _dartDefineApiUrl = String.fromEnvironment('API_BASE_URL');
  static const String _dartDefineOutletCode = String.fromEnvironment('OUTLET_CODE');
  static const String _dartDefineAppEnv = String.fromEnvironment('APP_ENV');

  static bool _loaded = false;

  static Future<void> initialize() async {
    if (_loaded) return;
    try {
      await dotenv.load(fileName: '.env.example');
    } catch (_) {
      // Fallback aman apabila dijalankan dalam lingkungan unit test tanpa asset bundle.
    }
    _loaded = true;
  }

  static String _read(String key, String fallback) {
    if (!dotenv.isInitialized) return fallback;
    final value = dotenv.env[key];
    if (value == null || value.trim().isEmpty) return fallback;
    return value.trim();
  }

  static String get appName => _read('APP_NAME', 'UMP POS - Mode Cafe');

  static String get appEnv =>
      _dartDefineAppEnv.isNotEmpty ? _dartDefineAppEnv : _read('APP_ENV', 'development');

  static String get outletCode =>
      _dartDefineOutletCode.isNotEmpty ? _dartDefineOutletCode : _read('OUTLET_CODE', 'CAFE-001');

  static String get outletName =>
      _read('OUTLET_NAME', 'UMP Coffee & Eatery - Cabang Pusat');

  static String get apiBaseUrl => _dartDefineApiUrl.isNotEmpty
      ? _dartDefineApiUrl
      : _read('API_BASE_URL', 'https://api.contoh-pusat-usaha.id/api/v1');

  static int get taxPercent =>
      int.tryParse(_read('TAX_PERCENT', '10')) ?? 10;
}
