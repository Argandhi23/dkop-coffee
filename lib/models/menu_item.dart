// Konsep OOP: Inheritance (Pewarisan)
abstract class MenuItem {
  // Konsep OOP: Encapsulation (Enkapsulasi)
  final String name;
  final double price;
  final String imagePath;

  MenuItem({
    required this.name,
    required this.price,
    required this.imagePath,
  });

  // Metode abstrak yang WAJIB di-override oleh subclass
  String get description;
}

// Coffee adalah subclass yang mewarisi dari MenuItem.
class Coffee extends MenuItem {
  final String origin;
  final int intensity; // Skala 1-5

  Coffee({
    required super.name,
    required super.price,
    required super.imagePath,
    required this.origin,
    required this.intensity,
  });

  @override
  String get description =>
      'Kopi spesial dari daerah $origin dengan tingkat intensitas $intensity dari 5. Sangat cocok untuk memulai hari Anda dengan semangat.';
}

// Pastry adalah subclass lain yang juga mewarisi dari MenuItem.
class Pastry extends MenuItem {
  final String mainIngredient;
  final bool isSweet;

  Pastry({
    required super.name,
    required super.price,
    required super.imagePath,
    required this.mainIngredient,
    required this.isSweet,
  });

  @override
  String get description =>
      'Kue lezat yang dibuat dengan bahan utama ${mainIngredient}. Cocok sebagai teman minum kopi Anda.';
}

// DIHAPUS: Daftar menu statis tidak lagi diperlukan di sini.
// final List<Coffee> coffeeList = [...];
// final List<Pastry> pastryList = [...];