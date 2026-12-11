enum MenuCategory {
  coffee('Kopi', 'BAR'),
  nonCoffee('Non-Kopi', 'BAR'),
  food('Makanan', 'DAPUR'),
  pastry('Pastry', 'DAPUR');

  const MenuCategory(this.label, this.station);

  final String label;
  final String station;
}

class MenuOption {
  const MenuOption({
    required this.name,
    required this.additionalPrice,
  });

  final String name;
  final int additionalPrice;

  Map<String, dynamic> toJson() => {
        'name': name,
        'additionalPrice': additionalPrice,
      };

  factory MenuOption.fromJson(Map<String, dynamic> json) => MenuOption(
        name: json['name'] as String,
        additionalPrice: json['additionalPrice'] as int,
      );
}

class CafeMenuItem {
  const CafeMenuItem({
    required this.id,
    required this.sku,
    required this.name,
    required this.category,
    required this.basePrice,
    required this.description,
    this.temperatureOptions = const [],
    this.sizeOptions = const [],
    this.toppingOptions = const [],
  });

  final String id;
  final String sku;
  final String name;
  final MenuCategory category;
  final int basePrice;
  final String description;
  final List<MenuOption> temperatureOptions;
  final List<MenuOption> sizeOptions;
  final List<MenuOption> toppingOptions;

  bool get hasCustomization =>
      temperatureOptions.isNotEmpty ||
      sizeOptions.isNotEmpty ||
      toppingOptions.isNotEmpty;
}
