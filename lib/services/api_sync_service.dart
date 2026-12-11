import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../models/order_models.dart';

class SyncResult {
  const SyncResult({
    required this.syncedCount,
    required this.isSimulated,
    required this.endpoint,
    required this.message,
  });

  final int syncedCount;
  final bool isSimulated;
  final String endpoint;
  final String message;
}

/// Layanan sinkronisasi data dari aplikasi Flutter (Offline-First) menuju
/// Backend Web Dashboard Pusat (Laravel / Go) menggunakan package `http`.
class ApiSyncService {
  ApiSyncService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Uri get syncEndpoint =>
      Uri.parse('${AppConfig.apiBaseUrl}/pos/transactions/sync');

  /// Mengirim kumpulan transaksi lokal berstatus `pending` ke server pusat.
  ///
  /// Pada proyek demo ini, jika `API_BASE_URL` masih mengarah ke domain contoh,
  /// layanan menjalankan simulasi sukses agar pemilik usaha dapat melihat alur
  /// kerja sinkronisasi tanpa memerlukan server produksi aktif.
  Future<SyncResult> syncPendingTransactions(
    List<CompletedTransaction> pendingTransactions,
  ) async {
    if (pendingTransactions.isEmpty) {
      return SyncResult(
        syncedCount: 0,
        isSimulated: true,
        endpoint: syncEndpoint.toString(),
        message: 'Tidak ada transaksi tertunda untuk disinkronkan.',
      );
    }

    final payload = {
      'outlet_code': AppConfig.outletCode,
      'sent_at': DateTime.now().toIso8601String(),
      'transactions': pendingTransactions.map((t) => t.toJson()).toList(),
    };

    // Mode demo: jika URL masih domain contoh, lakukan simulasi respons sukses.
    if (AppConfig.apiBaseUrl.contains('contoh-pusat-usaha.id')) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      return SyncResult(
        syncedCount: pendingTransactions.length,
        isSimulated: true,
        endpoint: syncEndpoint.toString(),
        message:
            'Simulasi sinkronisasi berhasil untuk ${pendingTransactions.length} transaksi ke endpoint pusat.',
      );
    }

    // Mode produksi: kirim HTTP POST JSON ke Backend Laravel / Go.
    final response = await _client
        .post(
          syncEndpoint,
          headers: const {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return SyncResult(
        syncedCount: pendingTransactions.length,
        isSimulated: false,
        endpoint: syncEndpoint.toString(),
        message:
            'Berhasil menyinkronkan ${pendingTransactions.length} transaksi ke server pusat.',
      );
    }

    throw Exception(
      'Gagal sinkronisasi (HTTP ${response.statusCode}): ${response.body}',
    );
  }
}
