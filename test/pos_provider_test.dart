import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ump_pos_cafe_demo/data/seed_menu_data.dart';
import 'package:ump_pos_cafe_demo/models/order_models.dart';
import 'package:ump_pos_cafe_demo/providers/pos_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Menambah item ke Open Bill dan menyimpannya ke storage lokal', () async {
    final provider = PosProvider();
    await provider.initialize(seedDemoIfEmpty: false);

    provider.selectTable('MEJA-03');
    await provider.addItemToCurrentBill(
      menu: SeedMenuData.items.first,
      temperature: 'Iced',
      size: 'Large',
      toppings: const ['Oat Milk'],
      extraPrice: 15000,
      notes: 'Less sugar',
    );

    expect(provider.currentItems.length, 1);
    expect(provider.currentSubtotal, 37000);
    expect(provider.currentTax, 3700);
    expect(provider.currentGrandTotal, 40700);

    // Simulasi restart aplikasi: muat ulang dari local storage
    final reloadedProvider = PosProvider();
    await reloadedProvider.initialize(seedDemoIfEmpty: false);
    reloadedProvider.selectTable('MEJA-03');

    expect(reloadedProvider.currentItems.length, 1);
    expect(reloadedProvider.currentItems.first.notes, 'Less sugar');
  });

  test('Checkout menyimpan transaksi sebagai pending lalu berhasil disinkronkan', () async {
    final provider = PosProvider();
    await provider.initialize(seedDemoIfEmpty: false);

    provider.selectTable('MEJA-01');
    await provider.addItemToCurrentBill(menu: SeedMenuData.items.last);

    final tx = await provider.checkoutCurrentBill(
      paymentMethod: 'Tunai',
      paidAmount: 50000,
    );

    expect(tx, isNotNull);
    expect(tx!.syncStatus, SyncStatus.pending);
    expect(provider.currentItems, isEmpty);
    expect(provider.pendingSyncCount, 1);

    // Saat masih mode offline, sinkronisasi ditahan
    final offlineResult = await provider.syncNow();
    expect(offlineResult.syncedCount, 0);

    // Saat online, transaksi tersinkronisasi
    provider.toggleOfflineMode(false);
    final onlineResult = await provider.syncNow();
    expect(onlineResult.syncedCount, 1);
    expect(provider.pendingSyncCount, 0);
  });
}
