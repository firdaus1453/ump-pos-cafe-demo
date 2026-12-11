import '../models/menu_item.dart';

/// Data master menu Cafe lokal untuk kebutuhan mode Offline-First.
/// Pada lingkungan produksi, daftar ini disinkronkan dari Web Dashboard Pusat
/// (Laravel / Go) ke penyimpanan lokal perangkat.
class SeedMenuData {
  const SeedMenuData._();

  static const List<MenuOption> _standardTemps = [
    MenuOption(name: 'Hot', additionalPrice: 0),
    MenuOption(name: 'Iced', additionalPrice: 2000),
  ];

  static const List<MenuOption> _standardSizes = [
    MenuOption(name: 'Regular', additionalPrice: 0),
    MenuOption(name: 'Large', additionalPrice: 5000),
  ];

  static const List<MenuOption> _drinkToppings = [
    MenuOption(name: 'Extra Espresso Shot', additionalPrice: 6000),
    MenuOption(name: 'Oat Milk', additionalPrice: 8000),
    MenuOption(name: 'Caramel Syrup', additionalPrice: 5000),
    MenuOption(name: 'Whipped Cream', additionalPrice: 5000),
  ];

  static const List<MenuOption> _foodToppings = [
    MenuOption(name: 'Telur Mata Sapi', additionalPrice: 5000),
    MenuOption(name: 'Keju Parut', additionalPrice: 6000),
    MenuOption(name: 'Sambal Matah', additionalPrice: 4000),
  ];

  static const List<String> cafeTables = [
    'TAKEAWAY',
    'MEJA-01',
    'MEJA-02',
    'MEJA-03',
    'MEJA-04',
    'MEJA-05',
    'MEJA-06',
    'MEJA-07',
    'MEJA-08',
  ];

  static String tableLabel(String tableId) {
    if (tableId == 'TAKEAWAY') return 'Take Away';
    return tableId.replaceAll('-', ' ');
  }

  static const List<CafeMenuItem> items = [
    CafeMenuItem(
      id: 'mnu-01',
      sku: 'COF-001',
      name: 'Kopi Susu Gula Aren',
      category: MenuCategory.coffee,
      basePrice: 22000,
      description: 'Espresso house blend, susu segar, dan gula aren organik.',
      temperatureOptions: _standardTemps,
      sizeOptions: _standardSizes,
      toppingOptions: _drinkToppings,
    ),
    CafeMenuItem(
      id: 'mnu-02',
      sku: 'COF-002',
      name: 'Americano House Blend',
      category: MenuCategory.coffee,
      basePrice: 18000,
      description: 'Double shot espresso arabika dengan air mineral murni.',
      temperatureOptions: _standardTemps,
      sizeOptions: _standardSizes,
      toppingOptions: _drinkToppings,
    ),
    CafeMenuItem(
      id: 'mnu-03',
      sku: 'COF-003',
      name: 'Caffe Latte',
      category: MenuCategory.coffee,
      basePrice: 24000,
      description: 'Espresso halus dengan steamed milk tekstur microfoam.',
      temperatureOptions: _standardTemps,
      sizeOptions: _standardSizes,
      toppingOptions: _drinkToppings,
    ),
    CafeMenuItem(
      id: 'mnu-04',
      sku: 'COF-004',
      name: 'Caramel Macchiato',
      category: MenuCategory.coffee,
      basePrice: 27000,
      description: 'Espresso, susu segar, sirup vanila, dan saus karamel.',
      temperatureOptions: _standardTemps,
      sizeOptions: _standardSizes,
      toppingOptions: _drinkToppings,
    ),
    CafeMenuItem(
      id: 'mnu-05',
      sku: 'NCO-001',
      name: 'Matcha Latte Ceremonial',
      category: MenuCategory.nonCoffee,
      basePrice: 26000,
      description: 'Bubuk matcha Jepang premium dengan susu segar.',
      temperatureOptions: _standardTemps,
      sizeOptions: _standardSizes,
      toppingOptions: _drinkToppings,
    ),
    CafeMenuItem(
      id: 'mnu-06',
      sku: 'NCO-002',
      name: 'Signature Dark Chocolate',
      category: MenuCategory.nonCoffee,
      basePrice: 25000,
      description: 'Cokelat hitam 70% dengan tekstur pekat dan lembut.',
      temperatureOptions: _standardTemps,
      sizeOptions: _standardSizes,
      toppingOptions: _drinkToppings,
    ),
    CafeMenuItem(
      id: 'mnu-07',
      sku: 'FOD-001',
      name: 'Nasi Goreng Spesial Cafe',
      category: MenuCategory.food,
      basePrice: 32000,
      description: 'Nasi goreng bumbu rempah, ayam suwir, acar, dan kerupuk.',
      toppingOptions: _foodToppings,
    ),
    CafeMenuItem(
      id: 'mnu-08',
      sku: 'FOD-002',
      name: 'Chicken Katsu Rice Bowl',
      category: MenuCategory.food,
      basePrice: 35000,
      description: 'Dada ayam katsu renyah, nasi hangat, salad, dan saus teriyaki.',
      toppingOptions: _foodToppings,
    ),
    CafeMenuItem(
      id: 'mnu-09',
      sku: 'PST-001',
      name: 'Butter Croissant',
      category: MenuCategory.pastry,
      basePrice: 20000,
      description: 'Croissant mentega panggang hangat berlapis renyah.',
    ),
    CafeMenuItem(
      id: 'mnu-10',
      sku: 'PST-002',
      name: 'Pain au Chocolat',
      category: MenuCategory.pastry,
      basePrice: 23000,
      description: 'Pastry renyah dengan isian dua batang cokelat panggang.',
    ),
  ];
}
