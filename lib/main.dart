import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'config/app_config.dart';
import 'providers/pos_provider.dart';
import 'screens/pos_home_screen.dart';

/// Titik masuk utama (Entry Point) aplikasi Flutter.
///
/// Tahapan inisialisasi:
/// 1. Memastikan binding Flutter siap sebelum pemanggilan operasi asynchronous.
/// 2. Memuat konfigurasi environment dari `.env.example` / `--dart-define`.
/// 3. Memuat data Open Bill & riwayat transaksi dari penyimpanan lokal (Offline-First).
/// 4. Menjalankan widget root aplikasi dengan Provider sebagai State Management.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.initialize();

  final posProvider = PosProvider();
  await posProvider.initialize();

  runApp(UmpPosCafeApp(posProvider: posProvider));
}

class UmpPosCafeApp extends StatelessWidget {
  const UmpPosCafeApp({super.key, required this.posProvider});

  final PosProvider posProvider;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PosProvider>.value(
      value: posProvider,
      child: MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1E293B),
            surface: const Color(0xFFF8FAFC),
          ),
        ),
        home: const PosHomeScreen(),
      ),
    );
  }
}
