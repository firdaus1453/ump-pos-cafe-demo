import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/app_config.dart';
import '../data/seed_menu_data.dart';
import '../models/menu_item.dart';
import '../providers/pos_provider.dart';
import '../utils/currency_formatter.dart';
import '../widgets/payment_dialog.dart';
import '../widgets/receipt_preview_dialog.dart';
import '../widgets/variant_dialog.dart';

class PosHomeScreen extends StatefulWidget {
  const PosHomeScreen({super.key});

  @override
  State<PosHomeScreen> createState() => _PosHomeScreenState();
}

class _PosHomeScreenState extends State<PosHomeScreen> {
  int _activeTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    final isCompact = MediaQuery.sizeOf(context).width < 820;

    final bodyContent = switch (_activeTabIndex) {
      0 => _CashierWorkspace(
          isCompact: isCompact,
          onOpenTables: () => setState(() => _activeTabIndex = 1),
        ),
      1 => _TablesWorkspace(onSelectTable: (tableId) {
          pos.selectTable(tableId);
          setState(() => _activeTabIndex = 0);
        }),
      _ => const _SyncHistoryWorkspace(),
    };

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppConfig.appName,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            Text(
              '${AppConfig.outletName} (${AppConfig.outletCode})',
              style: const TextStyle(fontSize: 11, color: Color(0xFFCBD5E1)),
            ),
          ],
        ),
        actions: [
          if (!isCompact)
            _ModeStatusChip(
              isOffline: pos.isOfflineSimulation,
              pendingCount: pos.pendingSyncCount,
              onToggle: () => pos.toggleOfflineMode(!pos.isOfflineSimulation),
            ),
          const SizedBox(width: 12),
        ],
      ),
      body: isCompact
          ? bodyContent
          : Row(
              children: [
                NavigationRail(
                  selectedIndex: _activeTabIndex,
                  onDestinationSelected: (idx) =>
                      setState(() => _activeTabIndex = idx),
                  backgroundColor: Colors.white,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    const NavigationRailDestination(
                      icon: Icon(Icons.point_of_sale_outlined),
                      selectedIcon: Icon(Icons.point_of_sale),
                      label: Text('Kasir'),
                    ),
                    NavigationRailDestination(
                      icon: Badge(
                        isLabelVisible: pos.openBills.isNotEmpty,
                        label: Text('${pos.openBills.length}'),
                        child: const Icon(Icons.table_restaurant_outlined),
                      ),
                      selectedIcon: const Icon(Icons.table_restaurant),
                      label: const Text('Meja'),
                    ),
                    NavigationRailDestination(
                      icon: Badge(
                        isLabelVisible: pos.pendingSyncCount > 0,
                        label: Text('${pos.pendingSyncCount}'),
                        child: const Icon(Icons.sync_outlined),
                      ),
                      selectedIcon: const Icon(Icons.sync),
                      label: const Text('Sinkron'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1, thickness: 1),
                Expanded(child: bodyContent),
              ],
            ),
      bottomNavigationBar: isCompact
          ? NavigationBar(
              selectedIndex: _activeTabIndex,
              onDestinationSelected: (idx) =>
                  setState(() => _activeTabIndex = idx),
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.point_of_sale_outlined),
                  selectedIcon: Icon(Icons.point_of_sale),
                  label: 'Kasir',
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: pos.openBills.isNotEmpty,
                    label: Text('${pos.openBills.length}'),
                    child: const Icon(Icons.table_restaurant_outlined),
                  ),
                  selectedIcon: const Icon(Icons.table_restaurant),
                  label: 'Meja',
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: pos.pendingSyncCount > 0,
                    label: Text('${pos.pendingSyncCount}'),
                    child: const Icon(Icons.sync_outlined),
                  ),
                  selectedIcon: const Icon(Icons.sync),
                  label: 'Sinkron',
                ),
              ],
            )
          : null,
    );
  }
}

class _ModeStatusChip extends StatelessWidget {
  const _ModeStatusChip({
    required this.isOffline,
    required this.pendingCount,
    required this.onToggle,
  });

  final bool isOffline;
  final int pendingCount;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onToggle,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Color(0xFF64748B)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      child: Text(
        isOffline
            ? 'Mode: Offline-First ($pendingCount antrean)'
            : 'Mode: Online ($pendingCount antrean)',
        style: const TextStyle(fontSize: 12),
      ),
    );
  }
}

class _CashierWorkspace extends StatelessWidget {
  const _CashierWorkspace({
    required this.isCompact,
    required this.onOpenTables,
  });

  final bool isCompact;
  final VoidCallback onOpenTables;

  Future<void> _onMenuTap(BuildContext context, CafeMenuItem item) async {
    final pos = context.read<PosProvider>();
    if (!item.hasCustomization) {
      await pos.addItemToCurrentBill(menu: item);
      return;
    }

    final result = await showDialog<VariantSelectionResult>(
      context: context,
      builder: (_) => VariantDialog(menu: item),
    );
    if (result == null) return;

    await pos.addItemToCurrentBill(
      menu: item,
      temperature: result.temperature,
      size: result.size,
      toppings: result.toppings,
      extraPrice: result.extraPrice,
      notes: result.notes,
    );
  }

  Future<void> _onCheckout(BuildContext context) async {
    final pos = context.read<PosProvider>();
    if (pos.currentItems.isEmpty) return;

    final result = await showDialog<PaymentResult>(
      context: context,
      builder: (_) => PaymentDialog(
        tableLabel: pos.selectedTableLabel,
        grandTotal: pos.currentGrandTotal,
      ),
    );
    if (result == null || !context.mounted) return;

    final tx = await pos.checkoutCurrentBill(
      paymentMethod: result.paymentMethod,
      paidAmount: result.paidAmount,
    );
    if (tx != null && context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (_) => ReceiptPreviewDialog.customerReceipt(transaction: tx),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    final menus = pos.filteredMenus;

    final menuCatalogPanel = Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: pos.setSearchQuery,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Cari menu atau kode SKU...',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: onOpenTables,
                icon: const Icon(Icons.table_restaurant, size: 18),
                label: Text(pos.selectedTableLabel),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('Semua Menu'),
                    selected: pos.selectedCategory == null,
                    onSelected: (_) => pos.setCategory(null),
                  ),
                ),
                ...MenuCategory.values.map(
                  (category) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(category.label),
                      selected: pos.selectedCategory == category,
                      onSelected: (_) => pos.setCategory(category),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: isCompact ? 200 : 250,
                mainAxisExtent: 174,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: menus.length,
              itemBuilder: (context, index) {
                final menu = menus[index];
                return Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => _onMenuTap(context, menu),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                menu.sku,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              Text(
                                menu.category.station,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF334155),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            menu.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            CurrencyFormatter.formatRupiah(menu.basePrice),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          if (menu.hasCustomization)
                            const Text(
                              'Varian / Topping',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF64748B),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );

    if (isCompact) {
      return Column(
        children: [
          Expanded(child: menuCatalogPanel),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Open Bill - ${pos.selectedTableLabel} (${pos.currentOpenBill?.totalItems ?? 0} item)',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF475569),
                        ),
                      ),
                      Text(
                        CurrencyFormatter.formatRupiah(pos.currentGrandTotal),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: pos.currentItems.isEmpty
                      ? null
                      : () => _onCheckout(context),
                  child: const Text('Bayar'),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        // Panel Kiri: Pencarian, Kategori, dan Grid Menu Cafe
        Expanded(flex: 7, child: menuCatalogPanel),
        const VerticalDivider(width: 1, thickness: 1),
        // Panel Kanan: Keranjang Open Bill, Cetak Tiket Dapur, Pembayaran
        SizedBox(
          width: 360,
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Open Bill - ${pos.selectedTableLabel}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Tersimpan otomatis secara lokal',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ),
                    if (pos.currentItems.isNotEmpty)
                      TextButton(
                        onPressed: pos.clearCurrentBill,
                        child: const Text('Kosongkan'),
                      ),
                  ],
                ),
                const Divider(height: 20),
                Expanded(
                  child: pos.currentItems.isEmpty
                      ? const Center(
                          child: Text(
                            'Belum ada pesanan pada meja ini.\nPilih menu di sebelah kiri untuk membuka bill.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Color(0xFF64748B)),
                          ),
                        )
                      : ListView.separated(
                          itemCount: pos.currentItems.length,
                          separatorBuilder: (_, _) => const Divider(height: 14),
                          itemBuilder: (context, index) {
                            final item = pos.currentItems[index];
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          if (item.variantSummary.isNotEmpty)
                                            Text(
                                              item.variantSummary,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: Color(0xFF64748B),
                                              ),
                                            ),
                                          if (item.notes.isNotEmpty)
                                            Text(
                                              'Catatan: ${item.notes}',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontStyle: FontStyle.italic,
                                                color: Color(0xFF475569),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      CurrencyFormatter.formatRupiah(item.subtotal),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    IconButton.outlined(
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () =>
                                          pos.updateItemQuantity(item.lineId, -1),
                                      icon: const Icon(Icons.remove, size: 16),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      child: Text('${item.quantity}'),
                                    ),
                                    IconButton.outlined(
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () =>
                                          pos.updateItemQuantity(item.lineId, 1),
                                      icon: const Icon(Icons.add, size: 16),
                                    ),
                                    const Spacer(),
                                    Text(
                                      'Stasiun: ${item.station}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                ),
                const Divider(height: 20),
                _SummaryRow('Subtotal', pos.currentSubtotal),
                const SizedBox(height: 4),
                _SummaryRow('Pajak (${AppConfig.taxPercent}%)', pos.currentTax),
                const SizedBox(height: 6),
                _SummaryRow('Total Tagihan', pos.currentGrandTotal, bold: true),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: pos.currentOpenBill == null
                            ? null
                            : () {
                                showDialog<void>(
                                  context: context,
                                  builder: (_) => ReceiptPreviewDialog.kitchenTicket(
                                    openBill: pos.currentOpenBill!,
                                  ),
                                );
                              },
                        child: const Text('Tiket Dapur/Bar'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: pos.currentItems.isEmpty
                            ? null
                            : () => _onCheckout(context),
                        child: const Text('Bayar'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.amount, {this.bold = false});

  final String label;
  final int amount;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: bold ? 15 : 13,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(CurrencyFormatter.formatRupiah(amount), style: style),
      ],
    );
  }
}

class _TablesWorkspace extends StatelessWidget {
  const _TablesWorkspace({required this.onSelectTable});

  final ValueChanged<String> onSelectTable;

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Manajemen Meja & Open Bill',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'Pilih meja untuk membuka pesanan baru atau melanjutkan Open Bill yang sedang berjalan.',
            style: TextStyle(color: Color(0xFF475569)),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 260,
                childAspectRatio: 1.5,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              itemCount: SeedMenuData.cafeTables.length,
              itemBuilder: (context, index) {
                final tableId = SeedMenuData.cafeTables[index];
                final bill = pos.openBills[tableId];
                final isOccupied = bill != null;
                final isSelected = pos.selectedTableId == tableId;

                return Card(
                  elevation: 0,
                  color: isOccupied ? const Color(0xFFF1F5F9) : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(
                      color: isSelected
                          ? const Color(0xFF0F172A)
                          : const Color(0xFFCBD5E1),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => onSelectTable(tableId),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                SeedMenuData.tableLabel(tableId),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                isOccupied ? 'OPEN BILL' : 'TERSEDIA',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isOccupied
                                      ? const Color(0xFF0F172A)
                                      : const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          if (isOccupied) ...[
                            Text('${bill.totalItems} item aktif'),
                            Text(
                              CurrencyFormatter.formatRupiah(
                                bill.calculateGrandTotal(AppConfig.taxPercent),
                              ),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'Dibuka pukul ${CurrencyFormatter.formatTime(bill.openedAt)}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ] else
                            const Text(
                              'Klik untuk mulai transaksi',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SyncHistoryWorkspace extends StatelessWidget {
  const _SyncHistoryWorkspace();

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Antrean Sinkronisasi Offline-First & Riwayat Transaksi',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Transaksi tersimpan di perangkat lokal terlebih dahulu, lalu dikirim ke Web Dashboard Pusat (Laravel / Go).',
                      style: TextStyle(color: Color(0xFF475569)),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: pos.isSyncing ? null : () => pos.syncNow(),
                icon: const Icon(Icons.cloud_upload_outlined, size: 18),
                label: Text(
                  pos.isSyncing ? 'Menyinkronkan...' : 'Sinkronkan ke Pusat',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE2E8F0)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Wrap(
              spacing: 28,
              runSpacing: 8,
              children: [
                Text('Endpoint API: ${AppConfig.apiBaseUrl}/pos/transactions/sync'),
                Text('Antrean Tertunda: ${pos.pendingSyncCount} transaksi'),
                Text(
                  'Total Omzet Hari Ini: ${CurrencyFormatter.formatRupiah(pos.totalSalesToday)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          if (pos.lastSyncMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              'Log terakhir: ${pos.lastSyncMessage}',
              style: const TextStyle(fontSize: 12, color: Color(0xFF334155)),
            ),
          ],
          const SizedBox(height: 16),
          Expanded(
            child: pos.transactions.isEmpty
                ? const Center(child: Text('Belum ada riwayat transaksi.'))
                : ListView.separated(
                    itemCount: pos.transactions.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final tx = pos.transactions[index];
                      return Card(
                        elevation: 0,
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        child: ListTile(
                          title: Text(
                            '${tx.invoiceNumber} - ${tx.tableLabel} (${tx.paymentMethod})',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${CurrencyFormatter.formatDateTime(tx.createdAt)} | ${tx.items.length} baris item | Status: ${tx.syncStatus.label}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                CurrencyFormatter.formatRupiah(tx.grandTotal),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                onPressed: () {
                                  showDialog<void>(
                                    context: context,
                                    builder: (_) =>
                                        ReceiptPreviewDialog.customerReceipt(
                                      transaction: tx,
                                    ),
                                  );
                                },
                                child: const Text('Struk'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
