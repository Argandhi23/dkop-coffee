// Konsep OOP: Inheritance (Pewarisan)
// MenuItem adalah kelas dasar (parent class) abstrak.
abstract class MenuItem {
  // Konsep OOP: Encapsulation (Enkapsulasi)
  // Properti ini akan dimiliki oleh semua subclass.
  final String name;
  final double price;
  final String imagePath;

  MenuItem({
    required this.name,
    required this.price,
    required this.imagePath,
  });

  // Metode abstrak yang WAJIB di-override oleh subclass (Polymorphism)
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

  // Konsep OOP: Polymorphism (Polimorfisme)
  // Meng-override metode 'description' dari parent class.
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

  // Implementasi 'description' yang berbeda untuk Pastry.
  @override
  String get description =>
      'Kue lezat yang dibuat dengan bahan utama ${mainIngredient}. Cocok sebagai teman minum kopi Anda.';
}

// --- DATA DUMMY ---

// Daftar yang HANYA berisi objek Coffee
final List<Coffee> coffeeList = [
  Coffee(
    name: 'Espresso',
    price: 18000,
    imagePath: 'assets/images/espresso.png',
    origin: 'Aceh Gayo',
    intensity: 5,
  ),
  Coffee(
    name: 'Americano',
    price: 22000,
    imagePath: 'assets/images/americano.png',
    origin: 'Bali Kintamani',
    intensity: 3,
  ),
  Coffee(
    name: 'Caffe Latte',
    price: 25000,
    imagePath: 'assets/images/latte.png',
    origin: 'Flores Bajawa',
    intensity: 2,
  ),
];

// Daftar yang HANYA berisi objek Pastry
final List<Pastry> pastryList = [
  Pastry(
    name: 'Red Velvet Cake',
    price: 35000,
    imagePath: 'assets/images/red_velvet.png', // Pastikan gambar ini ada
    mainIngredient: 'Tepung & Cokelat',
    isSweet: true,
  ),
  Pastry(
    name: 'Croissant',
    price: 28000,
    imagePath: 'assets/images/croissant.png', // Pastikan gambar ini ada
    mainIngredient: 'Mentega & Tepung',
    isSweet: false,
  ),
];

