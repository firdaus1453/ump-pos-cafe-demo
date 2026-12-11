class OrderLineItem {
  const OrderLineItem({
    required this.lineId,
    required this.menuId,
    required this.sku,
    required this.name,
    required this.station,
    required this.basePrice,
    required this.quantity,
    this.selectedTemperature,
    this.selectedSize,
    this.selectedToppings = const [],
    this.extraPrice = 0,
    this.notes = '',
  });

  final String lineId;
  final String menuId;
  final String sku;
  final String name;
  final String station; // BAR atau DAPUR
  final int basePrice;
  final int quantity;
  final String? selectedTemperature;
  final String? selectedSize;
  final List<String> selectedToppings;
  final int extraPrice;
  final String notes;

  int get unitPrice => basePrice + extraPrice;
  int get subtotal => unitPrice * quantity;

  String get variantSummary {
    final parts = <String>[];
    if (selectedTemperature != null && selectedTemperature!.isNotEmpty) {
      parts.add(selectedTemperature!);
    }
    if (selectedSize != null && selectedSize!.isNotEmpty) {
      parts.add(selectedSize!);
    }
    if (selectedToppings.isNotEmpty) {
      parts.add('Topping: ${selectedToppings.join(', ')}');
    }
    return parts.join(' | ');
  }

  OrderLineItem copyWith({
    int? quantity,
    String? notes,
  }) {
    return OrderLineItem(
      lineId: lineId,
      menuId: menuId,
      sku: sku,
      name: name,
      station: station,
      basePrice: basePrice,
      quantity: quantity ?? this.quantity,
      selectedTemperature: selectedTemperature,
      selectedSize: selectedSize,
      selectedToppings: selectedToppings,
      extraPrice: extraPrice,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'lineId': lineId,
        'menuId': menuId,
        'sku': sku,
        'name': name,
        'station': station,
        'basePrice': basePrice,
        'quantity': quantity,
        'selectedTemperature': selectedTemperature,
        'selectedSize': selectedSize,
        'selectedToppings': selectedToppings,
        'extraPrice': extraPrice,
        'notes': notes,
      };

  factory OrderLineItem.fromJson(Map<String, dynamic> json) => OrderLineItem(
        lineId: json['lineId'] as String,
        menuId: json['menuId'] as String,
        sku: json['sku'] as String,
        name: json['name'] as String,
        station: json['station'] as String,
        basePrice: json['basePrice'] as int,
        quantity: json['quantity'] as int,
        selectedTemperature: json['selectedTemperature'] as String?,
        selectedSize: json['selectedSize'] as String?,
        selectedToppings:
            (json['selectedToppings'] as List<dynamic>? ?? []).cast<String>(),
        extraPrice: json['extraPrice'] as int? ?? 0,
        notes: json['notes'] as String? ?? '',
      );
}

class OpenBill {
  const OpenBill({
    required this.tableId,
    required this.tableLabel,
    required this.customerName,
    required this.openedAt,
    required this.items,
  });

  final String tableId;
  final String tableLabel;
  final String customerName;
  final DateTime openedAt;
  final List<OrderLineItem> items;

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);
  int get subtotal => items.fold(0, (sum, item) => sum + item.subtotal);

  int calculateTax(int taxPercent) => (subtotal * taxPercent / 100).round();
  int calculateGrandTotal(int taxPercent) => subtotal + calculateTax(taxPercent);

  OpenBill copyWith({
    String? customerName,
    List<OrderLineItem>? items,
  }) {
    return OpenBill(
      tableId: tableId,
      tableLabel: tableLabel,
      customerName: customerName ?? this.customerName,
      openedAt: openedAt,
      items: items ?? this.items,
    );
  }

  Map<String, dynamic> toJson() => {
        'tableId': tableId,
        'tableLabel': tableLabel,
        'customerName': customerName,
        'openedAt': openedAt.toIso8601String(),
        'items': items.map((e) => e.toJson()).toList(),
      };

  factory OpenBill.fromJson(Map<String, dynamic> json) => OpenBill(
        tableId: json['tableId'] as String,
        tableLabel: json['tableLabel'] as String,
        customerName: json['customerName'] as String? ?? 'Tamu',
        openedAt: DateTime.parse(json['openedAt'] as String),
        items: (json['items'] as List<dynamic>)
            .map((e) => OrderLineItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

enum SyncStatus {
  pending('Menunggu Sinkronisasi'),
  synced('Tersinkron ke Pusat');

  const SyncStatus(this.label);

  final String label;
}

class CompletedTransaction {
  const CompletedTransaction({
    required this.invoiceNumber,
    required this.outletCode,
    required this.tableLabel,
    required this.customerName,
    required this.paymentMethod,
    required this.items,
    required this.subtotal,
    required this.taxAmount,
    required this.grandTotal,
    required this.paidAmount,
    required this.changeAmount,
    required this.createdAt,
    required this.syncStatus,
    this.syncedAt,
  });

  final String invoiceNumber;
  final String outletCode;
  final String tableLabel;
  final String customerName;
  final String paymentMethod;
  final List<OrderLineItem> items;
  final int subtotal;
  final int taxAmount;
  final int grandTotal;
  final int paidAmount;
  final int changeAmount;
  final DateTime createdAt;
  final SyncStatus syncStatus;
  final DateTime? syncedAt;

  CompletedTransaction copyWith({
    SyncStatus? syncStatus,
    DateTime? syncedAt,
  }) {
    return CompletedTransaction(
      invoiceNumber: invoiceNumber,
      outletCode: outletCode,
      tableLabel: tableLabel,
      customerName: customerName,
      paymentMethod: paymentMethod,
      items: items,
      subtotal: subtotal,
      taxAmount: taxAmount,
      grandTotal: grandTotal,
      paidAmount: paidAmount,
      changeAmount: changeAmount,
      createdAt: createdAt,
      syncStatus: syncStatus ?? this.syncStatus,
      syncedAt: syncedAt ?? this.syncedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'invoiceNumber': invoiceNumber,
        'outletCode': outletCode,
        'tableLabel': tableLabel,
        'customerName': customerName,
        'paymentMethod': paymentMethod,
        'items': items.map((e) => e.toJson()).toList(),
        'subtotal': subtotal,
        'taxAmount': taxAmount,
        'grandTotal': grandTotal,
        'paidAmount': paidAmount,
        'changeAmount': changeAmount,
        'createdAt': createdAt.toIso8601String(),
        'syncStatus': syncStatus.name,
        'syncedAt': syncedAt?.toIso8601String(),
      };

  factory CompletedTransaction.fromJson(Map<String, dynamic> json) =>
      CompletedTransaction(
        invoiceNumber: json['invoiceNumber'] as String,
        outletCode: json['outletCode'] as String,
        tableLabel: json['tableLabel'] as String,
        customerName: json['customerName'] as String? ?? 'Tamu',
        paymentMethod: json['paymentMethod'] as String,
        items: (json['items'] as List<dynamic>)
            .map((e) => OrderLineItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        subtotal: json['subtotal'] as int,
        taxAmount: json['taxAmount'] as int,
        grandTotal: json['grandTotal'] as int,
        paidAmount: json['paidAmount'] as int,
        changeAmount: json['changeAmount'] as int,
        createdAt: DateTime.parse(json['createdAt'] as String),
        syncStatus: SyncStatus.values.byName(json['syncStatus'] as String),
        syncedAt: json['syncedAt'] != null
            ? DateTime.parse(json['syncedAt'] as String)
            : null,
      );
}
