import 'package:material_ui/material_ui.dart';

import '../models/menu_item.dart';
import '../utils/currency_formatter.dart';

class VariantSelectionResult {
  const VariantSelectionResult({
    required this.temperature,
    required this.size,
    required this.toppings,
    required this.extraPrice,
    required this.notes,
  });

  final String? temperature;
  final String? size;
  final List<String> toppings;
  final int extraPrice;
  final String notes;
}

class VariantDialog extends StatefulWidget {
  const VariantDialog({super.key, required this.menu});

  final CafeMenuItem menu;

  @override
  State<VariantDialog> createState() => _VariantDialogState();
}

class _VariantDialogState extends State<VariantDialog> {
  MenuOption? _selectedTemp;
  MenuOption? _selectedSize;
  final Set<MenuOption> _selectedToppings = {};
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.menu.temperatureOptions.isNotEmpty) {
      _selectedTemp = widget.menu.temperatureOptions.first;
    }
    if (widget.menu.sizeOptions.isNotEmpty) {
      _selectedSize = widget.menu.sizeOptions.first;
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  int get _extraPrice {
    var total = 0;
    if (_selectedTemp != null) total += _selectedTemp!.additionalPrice;
    if (_selectedSize != null) total += _selectedSize!.additionalPrice;
    for (final topping in _selectedToppings) {
      total += topping.additionalPrice;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final finalPrice = widget.menu.basePrice + _extraPrice;

    return AlertDialog(
      title: Text('${widget.menu.name} (${widget.menu.sku})'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.menu.description,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              if (widget.menu.temperatureOptions.isNotEmpty) ...[
                const Text(
                  'Pilihan Suhu',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: widget.menu.temperatureOptions.map((option) {
                    final selected = _selectedTemp == option;
                    return ChoiceChip(
                      label: Text(
                        option.additionalPrice > 0
                            ? '${option.name} (+${CurrencyFormatter.formatRupiah(option.additionalPrice)})'
                            : option.name,
                      ),
                      selected: selected,
                      onSelected: (_) => setState(() => _selectedTemp = option),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
              ],
              if (widget.menu.sizeOptions.isNotEmpty) ...[
                const Text(
                  'Ukuran Gelas',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: widget.menu.sizeOptions.map((option) {
                    final selected = _selectedSize == option;
                    return ChoiceChip(
                      label: Text(
                        option.additionalPrice > 0
                            ? '${option.name} (+${CurrencyFormatter.formatRupiah(option.additionalPrice)})'
                            : option.name,
                      ),
                      selected: selected,
                      onSelected: (_) => setState(() => _selectedSize = option),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
              ],
              if (widget.menu.toppingOptions.isNotEmpty) ...[
                const Text(
                  'Tambahan Topping (Opsional)',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.menu.toppingOptions.map((option) {
                    final selected = _selectedToppings.contains(option);
                    return FilterChip(
                      label: Text(
                        '${option.name} (+${CurrencyFormatter.formatRupiah(option.additionalPrice)})',
                      ),
                      selected: selected,
                      onSelected: (checked) {
                        setState(() {
                          if (checked) {
                            _selectedToppings.add(option);
                          } else {
                            _selectedToppings.remove(option);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
              ],
              TextField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Catatan Barista / Dapur',
                  hintText: 'Contoh: Less sugar, es sedikit',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop(
              VariantSelectionResult(
                temperature: _selectedTemp?.name,
                size: _selectedSize?.name,
                toppings: _selectedToppings.map((e) => e.name).toList(),
                extraPrice: _extraPrice,
                notes: _notesController.text,
              ),
            );
          },
          child: Text('Tambah (${CurrencyFormatter.formatRupiah(finalPrice)})'),
        ),
      ],
    );
  }
}
