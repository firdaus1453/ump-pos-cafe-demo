import 'package:material_ui/material_ui.dart';

import '../utils/currency_formatter.dart';

class PaymentResult {
  const PaymentResult({
    required this.paymentMethod,
    required this.paidAmount,
  });

  final String paymentMethod;
  final int paidAmount;
}

class PaymentDialog extends StatefulWidget {
  const PaymentDialog({
    super.key,
    required this.tableLabel,
    required this.grandTotal,
  });

  final String tableLabel;
  final int grandTotal;

  @override
  State<PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<PaymentDialog> {
  String _method = 'Tunai';
  late final TextEditingController _paidController;

  static const List<String> _methods = ['Tunai', 'QRIS', 'Kartu Debit'];

  @override
  void initState() {
    super.initState();
    _paidController = TextEditingController(text: widget.grandTotal.toString());
  }

  @override
  void dispose() {
    _paidController.dispose();
    super.dispose();
  }

  int get _paidAmount => int.tryParse(_paidController.text.trim()) ?? 0;
  int get _change => _paidAmount - widget.grandTotal;

  @override
  Widget build(BuildContext context) {
    final isCash = _method == 'Tunai';
    final canSubmit = !isCash || _paidAmount >= widget.grandTotal;

    return AlertDialog(
      title: Text('Pembayaran - ${widget.tableLabel}'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Tagihan'),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormatter.formatRupiah(widget.grandTotal),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Metode Pembayaran',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _methods.map((method) {
                return ChoiceChip(
                  label: Text(method),
                  selected: _method == method,
                  onSelected: (_) {
                    setState(() {
                      _method = method;
                      if (method != 'Tunai') {
                        _paidController.text = widget.grandTotal.toString();
                      }
                    });
                  },
                );
              }).toList(),
            ),
            if (isCash) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _paidController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Nominal Uang Diterima (Rp)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _change >= 0
                    ? 'Kembalian: ${CurrencyFormatter.formatRupiah(_change)}'
                    : 'Nominal masih kurang ${CurrencyFormatter.formatRupiah(-_change)}',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _change >= 0
                      ? const Color(0xFF0F172A)
                      : const Color(0xFFB91C1C),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: canSubmit
              ? () {
                  Navigator.of(context).pop(
                    PaymentResult(
                      paymentMethod: _method,
                      paidAmount: isCash ? _paidAmount : widget.grandTotal,
                    ),
                  );
                }
              : null,
          child: const Text('Selesaikan & Simpan Lokal'),
        ),
      ],
    );
  }
}
