import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../models/order_models.dart';
import '../utils/currency_formatter.dart';

class ReceiptPreviewDialog extends StatelessWidget {
  const ReceiptPreviewDialog.kitchenTicket({
    super.key,
    required OpenBill this.openBill,
  }) : transaction = null;

  const ReceiptPreviewDialog.customerReceipt({
    super.key,
    required CompletedTransaction this.transaction,
  }) : openBill = null;

  final OpenBill? openBill;
  final CompletedTransaction? transaction;

  @override
  Widget build(BuildContext context) {
    final currentBill = openBill;
    final isKitchen = currentBill != null;

    return AlertDialog(
      title: Text(
        isKitchen
            ? 'Pratinjau Tiket Dapur & Bar (Thermal 58mm)'
            : 'Pratinjau Struk Pelanggan (Thermal 58mm)',
      ),
      content: SizedBox(
        width: 340,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            border: Border.all(color: const Color(0xFFCBD5E1)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: SingleChildScrollView(
            child: DefaultTextStyle(
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: Color(0xFF0F172A),
                height: 1.45,
              ),
              child: currentBill != null
                  ? _buildKitchenTicket(currentBill)
                  : _buildCustomerReceipt(transaction!),
            ),
          ),
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Tutup Pratinjau'),
        ),
      ],
    );
  }

  Widget _buildKitchenTicket(OpenBill bill) {
    final barItems = bill.items.where((i) => i.station == 'BAR').toList();
    final kitchenItems = bill.items.where((i) => i.station == 'DAPUR').toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Center(
          child: Text(
            'TIKET PESANAN DAPUR / BAR',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Center(child: Text(AppConfig.outletName)),
        const Text('--------------------------------'),
        Text('Meja   : ${bill.tableLabel}'),
        Text('Waktu  : ${CurrencyFormatter.formatDateTime(DateTime.now())}'),
        Text('Total  : ${bill.totalItems} item'),
        const Text('--------------------------------'),
        if (barItems.isNotEmpty) ...[
          const Text('[STASIUN BAR]', style: TextStyle(fontWeight: FontWeight.bold)),
          ...barItems.map(_ticketLine),
          const SizedBox(height: 8),
        ],
        if (kitchenItems.isNotEmpty) ...[
          const Text('[STASIUN DAPUR]', style: TextStyle(fontWeight: FontWeight.bold)),
          ...kitchenItems.map(_ticketLine),
        ],
        const Text('--------------------------------'),
        const Center(child: Text('Siap kirim ke printer USB / Bluetooth')),
      ],
    );
  }

  Widget _ticketLine(OrderLineItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${item.quantity}x ${item.name}'),
          if (item.variantSummary.isNotEmpty) Text('   ${item.variantSummary}'),
          if (item.notes.isNotEmpty) Text('   Catatan: ${item.notes}'),
        ],
      ),
    );
  }

  Widget _buildCustomerReceipt(CompletedTransaction tx) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(
            AppConfig.outletName.toUpperCase(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Center(child: Text('Kode Cabang: ${tx.outletCode}')),
        const Text('--------------------------------'),
        Text('No. Nota : ${tx.invoiceNumber}'),
        Text('Meja     : ${tx.tableLabel}'),
        Text('Tanggal  : ${CurrencyFormatter.formatDateTime(tx.createdAt)}'),
        Text('Bayar    : ${tx.paymentMethod}'),
        const Text('--------------------------------'),
        ...tx.items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${item.name} (${item.quantity}x)'),
                if (item.variantSummary.isNotEmpty)
                  Text('  ${item.variantSummary}'),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(CurrencyFormatter.formatRupiah(item.subtotal)),
                ),
              ],
            ),
          ),
        ),
        const Text('--------------------------------'),
        _receiptRow('Subtotal', CurrencyFormatter.formatRupiah(tx.subtotal)),
        _receiptRow(
          'Pajak (${AppConfig.taxPercent}%)',
          CurrencyFormatter.formatRupiah(tx.taxAmount),
        ),
        _receiptRow(
          'TOTAL',
          CurrencyFormatter.formatRupiah(tx.grandTotal),
          bold: true,
        ),
        _receiptRow('Dibayar', CurrencyFormatter.formatRupiah(tx.paidAmount)),
        _receiptRow('Kembali', CurrencyFormatter.formatRupiah(tx.changeAmount)),
        const Text('--------------------------------'),
        Center(child: Text('Status: ${tx.syncStatus.label}')),
        const Center(child: Text('Terima kasih atas kunjungan Anda')),
      ],
    );
  }

  Widget _receiptRow(String label, String value, {bool bold = false}) {
    final style = TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}
