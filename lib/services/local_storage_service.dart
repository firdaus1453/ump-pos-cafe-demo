import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/order_models.dart';

/// Layanan penyimpanan lokal (Offline-First) berbasis `shared_preferences`.
///
/// Seluruh Open Bill dan riwayat transaksi tersimpan terlebih dahulu di perangkat
/// lokal (tablet kasir) sehingga operasional tetap berjalan saat koneksi internet terputus.
/// Ketika koneksi kembali tersedia, transaksi dengan status `pending` dikirim ke server pusat.
class LocalStorageService {
  static const String _openBillsKey = 'ump_pos_cafe_open_bills_v1';
  static const String _transactionsKey = 'ump_pos_cafe_transactions_v1';

  Future<Map<String, OpenBill>> loadOpenBills() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_openBillsKey);
    if (raw == null || raw.isEmpty) return {};

    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (key, value) => MapEntry(
        key,
        OpenBill.fromJson(value as Map<String, dynamic>),
      ),
    );
  }

  Future<void> saveOpenBills(Map<String, OpenBill> openBills) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      openBills.map((key, value) => MapEntry(key, value.toJson())),
    );
    await prefs.setString(_openBillsKey, encoded);
  }

  Future<List<CompletedTransaction>> loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_transactionsKey);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => CompletedTransaction.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTransactions(List<CompletedTransaction> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(transactions.map((e) => e.toJson()).toList());
    await prefs.setString(_transactionsKey, encoded);
  }
}
