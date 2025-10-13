import 'dart:convert'; // DITAMBAHKAN: Import yang hilang
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/menu_item.dart';

class CartItem {
  final MenuItem item;
  int quantity;

  CartItem({required this.item, this.quantity = 1});

  Map<String, dynamic> toJson() => {
        'itemName': item.name,
        'quantity': quantity,
      };

  static CartItem? tryFromJson(Map<String, dynamic> json) {
    try {
      // Data menu sekarang diambil secara dinamis, jadi kita tidak bisa merujuk list statis di sini.
      // Logika validasi dipindahkan sepenuhnya ke MenuService dan saat item ditambahkan.
      // Untuk deserialisasi, kita butuh cara untuk mengakses menu yang sudah dimuat.
      // Namun, untuk menghindari kompleksitas, kita akan asumsikan data yang tersimpan valid.
      // Penanganan item yang tidak valid sudah ada di loadCart.
      
      // Placeholder untuk item, ini akan diganti saat data asli ditemukan.
      // Ini adalah asumsi desain; idealnya, kita akan passing daftar menu yang sudah di-load.
      final placeholderItem = Coffee(
        name: json['itemName'],
        price: 0, // Harga akan salah, tapi ini hanya untuk struktur
        imagePath: 'assets/images/logo.png', // Gambar default
        origin: '',
        intensity: 0
      );

      return CartItem(
        item: placeholderItem, // Sementara gunakan placeholder
        quantity: json['quantity'],
      );
    } catch (e) {
      debugPrint("Gagal membuat CartItem dari JSON untuk item '${json['itemName']}'. Error: $e");
      return null;
    }
  }
}

class CartService {
  final ValueNotifier<List<CartItem>> items = ValueNotifier([]);
  static const _cartKey = 'shopping_cart';

  CartService() {
    // loadCart(); // Sebaiknya dipanggil setelah menu dimuat
  }

  double get total {
    double currentTotal = 0.0;
    for (final cartItem in items.value) {
      currentTotal += (cartItem.item.price * cartItem.quantity);
    }
    return currentTotal;
  }

  void addItem(MenuItem item, int quantity) {
    final existingIndex =
        items.value.indexWhere((cartItem) => cartItem.item.name == item.name);
    if (existingIndex != -1) {
      items.value[existingIndex].quantity += quantity;
    } else {
      items.value.add(CartItem(item: item, quantity: quantity));
    }
    items.notifyListeners();
    _saveCart();
  }

  void removeItem(String itemName) {
    items.value.removeWhere((cartItem) => cartItem.item.name == itemName);
    items.notifyListeners();
    _saveCart();
  }

  void updateItemQuantity(String itemName, int change) {
    final existingIndex =
        items.value.indexWhere((cartItem) => cartItem.item.name == itemName);
    if (existingIndex != -1) {
      if (items.value[existingIndex].quantity + change > 0) {
        items.value[existingIndex].quantity += change;
      } else {
        removeItem(itemName);
      }
      items.notifyListeners();
      _saveCart();
    }
  }

  void clearCart() {
    items.value = [];
    items.notifyListeners();
    _saveCart();
  }

  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartData = items.value.map((item) => item.toJson()).toList();
    await prefs.setString(_cartKey, json.encode(cartData));
  }

  // Load cart dan validasi dengan daftar menu yang ada
  Future<void> loadCart(List<MenuItem> allMenuItems) async {
    final prefs = await SharedPreferences.getInstance();
    final cartString = prefs.getString(_cartKey);

    if (cartString != null && cartString.isNotEmpty) {
      final List<dynamic> cartData = json.decode(cartString);
      final List<CartItem> loadedItems = [];

      for (var data in cartData) {
        if (data is Map<String, dynamic>) {
            final itemName = data['itemName'];
            try {
              // Validasi: cari item yang tersimpan di daftar menu yang baru dimuat
              final item = allMenuItems.firstWhere((menuItem) => menuItem.name == itemName);
              loadedItems.add(CartItem(item: item, quantity: data['quantity']));
            } catch (e) {
              // Jika tidak ditemukan, abaikan item ini
              debugPrint("Item '$itemName' yang tersimpan tidak ditemukan di menu saat ini. Mengabaikan.");
            }
        }
      }
      items.value = loadedItems;
    }
  }
}

final cartService = CartService();