import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import '../data/seed_menu_data.dart';
import '../models/menu_item.dart';
import '../models/order_models.dart';
import '../services/api_sync_service.dart';
import '../services/local_storage_service.dart';

/// State Management utama menggunakan package `provider` (ChangeNotifier).
///
/// Kelas ini memisahkan logika bisnis POS (keranjang, open bill, pembayaran,
/// penyimpanan lokal, dan sinkronisasi) dari tampilan antarmuka (UI).
class PosProvider extends ChangeNotifier {
  PosProvider({
    LocalStorageService? localStorage,
    ApiSyncService? apiSyncService,
  })  : _localStorage = localStorage ?? LocalStorageService(),
        _apiSyncService = apiSyncService ?? ApiSyncService();

  final LocalStorageService _localStorage;
  final ApiSyncService _apiSyncService;

  bool _isInitialized = false;
  bool _isSyncing = false;
  bool _isOfflineSimulation = true;
  String _selectedTableId = 'MEJA-01';
  MenuCategory? _selectedCategory;
  String _searchQuery = '';
  String? _lastSyncMessage;

  Map<String, OpenBill> _openBills = {};
  List<CompletedTransaction> _transactions = [];

  bool get isInitialized => _isInitialized;
  bool get isSyncing => _isSyncing;
  bool get isOfflineSimulation => _isOfflineSimulation;
  String get selectedTableId => _selectedTableId;
  String get selectedTableLabel => SeedMenuData.tableLabel(_selectedTableId);
  MenuCategory? get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  String? get lastSyncMessage => _lastSyncMessage;

  Map<String, OpenBill> get openBills => Map.unmodifiable(_openBills);
  List<CompletedTransaction> get transactions => List.unmodifiable(_transactions);

  OpenBill? get currentOpenBill => _openBills[_selectedTableId];
  List<OrderLineItem> get currentItems => currentOpenBill?.items ?? const [];

  int get currentSubtotal => currentOpenBill?.subtotal ?? 0;
  int get currentTax => currentOpenBill?.calculateTax(AppConfig.taxPercent) ?? 0;
  int get currentGrandTotal =>
      currentOpenBill?.calculateGrandTotal(AppConfig.taxPercent) ?? 0;

  int get pendingSyncCount => _transactions
      .where((t) => t.syncStatus == SyncStatus.pending)
      .length;

  int get totalSalesToday =>
      _transactions.fold(0, (sum, tx) => sum + tx.grandTotal);

  List<CafeMenuItem> get filteredMenus {
    return SeedMenuData.items.where((item) {
      final matchesCategory =
          _selectedCategory == null || item.category == _selectedCategory;
      final q = _searchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.sku.toLowerCase().contains(q);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  Future<void> initialize({bool seedDemoIfEmpty = true}) async {
    _openBills = await _localStorage.loadOpenBills();
    _transactions = await _localStorage.loadTransactions();

    if (seedDemoIfEmpty && _openBills.isEmpty && _transactions.isEmpty) {
      _seedInitialDemoData();
      await _persistAll();
    }

    _isInitialized = true;
    notifyListeners();
  }

  void _seedInitialDemoData() {
    final now = DateTime.now();
    _openBills['MEJA-02'] = OpenBill(
      tableId: 'MEJA-02',
      tableLabel: 'MEJA 02',
      customerName: 'Tamu Meja 02',
      openedAt: now.subtract(const Duration(minutes: 18)),
      items: const [
        OrderLineItem(
          lineId: 'seed-1',
          menuId: 'mnu-01',
          sku: 'COF-001',
          name: 'Kopi Susu Gula Aren',
          station: 'BAR',
          basePrice: 22000,
          quantity: 2,
          selectedTemperature: 'Iced',
          selectedSize: 'Regular',
          selectedToppings: ['Oat Milk'],
          extraPrice: 10000,
          notes: 'Less sugar',
        ),
        OrderLineItem(
          lineId: 'seed-2',
          menuId: 'mnu-09',
          sku: 'PST-001',
          name: 'Butter Croissant',
          station: 'DAPUR',
          basePrice: 20000,
          quantity: 1,
          notes: 'Hangatkan sebentar',
        ),
      ],
    );

    _transactions = [
      CompletedTransaction(
        invoiceNumber: 'INV-${AppConfig.outletCode}-0001',
        outletCode: AppConfig.outletCode,
        tableLabel: 'Take Away',
        customerName: 'Pelanggan Walk-In',
        paymentMethod: 'QRIS',
        items: const [
          OrderLineItem(
            lineId: 'seed-tx-1',
            menuId: 'mnu-03',
            sku: 'COF-003',
            name: 'Caffe Latte',
            station: 'BAR',
            basePrice: 24000,
            quantity: 1,
            selectedTemperature: 'Hot',
            selectedSize: 'Large',
            extraPrice: 5000,
          ),
        ],
        subtotal: 29000,
        taxAmount: 2900,
        grandTotal: 31900,
        paidAmount: 31900,
        changeAmount: 0,
        createdAt: now.subtract(const Duration(minutes: 42)),
        syncStatus: SyncStatus.pending,
      ),
    ];
  }

  void selectTable(String tableId) {
    _selectedTableId = tableId;
    notifyListeners();
  }

  void setCategory(MenuCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleOfflineMode(bool offline) {
    _isOfflineSimulation = offline;
    notifyListeners();
  }

  Future<void> addItemToCurrentBill({
    required CafeMenuItem menu,
    String? temperature,
    String? size,
    List<String> toppings = const [],
    int extraPrice = 0,
    String notes = '',
  }) async {
    final existingBill = _openBills[_selectedTableId];
    final items = List<OrderLineItem>.from(existingBill?.items ?? const []);

    final signature =
        '${menu.id}|${temperature ?? ''}|${size ?? ''}|${toppings.join(',')}|${notes.trim()}';
    final existingIndex = items.indexWhere((i) => i.lineId == signature);

    if (existingIndex >= 0) {
      final existing = items[existingIndex];
      items[existingIndex] = existing.copyWith(quantity: existing.quantity + 1);
    } else {
      items.add(
        OrderLineItem(
          lineId: signature,
          menuId: menu.id,
          sku: menu.sku,
          name: menu.name,
          station: menu.category.station,
          basePrice: menu.basePrice,
          quantity: 1,
          selectedTemperature: temperature,
          selectedSize: size,
          selectedToppings: List<String>.from(toppings),
          extraPrice: extraPrice,
          notes: notes.trim(),
        ),
      );
    }

    _openBills[_selectedTableId] = OpenBill(
      tableId: _selectedTableId,
      tableLabel: SeedMenuData.tableLabel(_selectedTableId),
      customerName: existingBill?.customerName ?? 'Tamu ${SeedMenuData.tableLabel(_selectedTableId)}',
      openedAt: existingBill?.openedAt ?? DateTime.now(),
      items: items,
    );

    await _localStorage.saveOpenBills(_openBills);
    notifyListeners();
  }

  Future<void> updateItemQuantity(String lineId, int delta) async {
    final bill = _openBills[_selectedTableId];
    if (bill == null) return;

    final items = List<OrderLineItem>.from(bill.items);
    final idx = items.indexWhere((i) => i.lineId == lineId);
    if (idx < 0) return;

    final nextQty = items[idx].quantity + delta;
    if (nextQty <= 0) {
      items.removeAt(idx);
    } else {
      items[idx] = items[idx].copyWith(quantity: nextQty);
    }

    if (items.isEmpty) {
      _openBills.remove(_selectedTableId);
    } else {
      _openBills[_selectedTableId] = bill.copyWith(items: items);
    }

    await _localStorage.saveOpenBills(_openBills);
    notifyListeners();
  }

  Future<void> clearCurrentBill() async {
    _openBills.remove(_selectedTableId);
    await _localStorage.saveOpenBills(_openBills);
    notifyListeners();
  }

  Future<CompletedTransaction?> checkoutCurrentBill({
    required String paymentMethod,
    required int paidAmount,
  }) async {
    final bill = _openBills[_selectedTableId];
    if (bill == null || bill.items.isEmpty) return null;

    final subtotal = bill.subtotal;
    final taxAmount = bill.calculateTax(AppConfig.taxPercent);
    final grandTotal = subtotal + taxAmount;
    final changeAmount = paidAmount - grandTotal;

    final nextSeq = (_transactions.length + 1).toString().padLeft(4, '0');
    final transaction = CompletedTransaction(
      invoiceNumber: 'INV-${AppConfig.outletCode}-$nextSeq',
      outletCode: AppConfig.outletCode,
      tableLabel: bill.tableLabel,
      customerName: bill.customerName,
      paymentMethod: paymentMethod,
      items: List<OrderLineItem>.from(bill.items),
      subtotal: subtotal,
      taxAmount: taxAmount,
      grandTotal: grandTotal,
      paidAmount: paidAmount,
      changeAmount: changeAmount < 0 ? 0 : changeAmount,
      createdAt: DateTime.now(),
      syncStatus: SyncStatus.pending,
    );

    _transactions = [transaction, ..._transactions];
    _openBills.remove(_selectedTableId);
    await _persistAll();
    notifyListeners();

    return transaction;
  }

  Future<SyncResult> syncNow() async {
    if (_isOfflineSimulation) {
      const result = SyncResult(
        syncedCount: 0,
        isSimulated: true,
        endpoint: '',
        message: 'Perangkat sedang dalam Mode Offline. Aktifkan Mode Online untuk sinkronisasi.',
      );
      _lastSyncMessage = result.message;
      notifyListeners();
      return result;
    }

    _isSyncing = true;
    notifyListeners();

    try {
      final pending = _transactions
          .where((t) => t.syncStatus == SyncStatus.pending)
          .toList();
      final result = await _apiSyncService.syncPendingTransactions(pending);

      if (result.syncedCount > 0) {
        final now = DateTime.now();
        _transactions = _transactions.map((tx) {
          if (tx.syncStatus == SyncStatus.pending) {
            return tx.copyWith(syncStatus: SyncStatus.synced, syncedAt: now);
          }
          return tx;
        }).toList();
        await _localStorage.saveTransactions(_transactions);
      }

      _lastSyncMessage = result.message;
      return result;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> _persistAll() async {
    await _localStorage.saveOpenBills(_openBills);
    await _localStorage.saveTransactions(_transactions);
  }
}
