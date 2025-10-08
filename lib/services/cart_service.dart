import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/menu_item.dart';

// Class untuk merepresentasikan item di dalam keranjang
class CartItem {
  final MenuItem item;
  int quantity;

  CartItem({required this.item, this.quantity = 1});

  // Fungsi untuk mengubah objek CartItem menjadi format yang bisa disimpan
  Map<String, dynamic> toJson() => {
        'itemName': item.name,
        'quantity': quantity,
      };

  // Fungsi untuk membuat objek CartItem dari data yang tersimpan
  // Dibuat 'static' dan bisa mengembalikan 'null' agar lebih aman
  static CartItem? tryFromJson(Map<String, dynamic> json) {
    try {
      final allItems = [...coffeeList, ...pastryList];
      final item = allItems.firstWhere((i) => i.name == json['itemName']);
      return CartItem(
        item: item,
        quantity: json['quantity'],
      );
    } catch (e) {
      // Jika item yang tersimpan tidak lagi ada di menu, abaikan saja
      debugPrint("Item '${json['itemName']}' yang tersimpan tidak valid dan akan diabaikan.");
      return null;
    }
  }
}

// Class utama yang mengelola semua logika keranjang
class CartService {
  final ValueNotifier<List<CartItem>> items = ValueNotifier([]);
  static const _cartKey = 'shopping_cart';

  CartService() {
    loadCart(); // Muat keranjang saat aplikasi dimulai
  }

  // Menghitung total harga dengan aman
  double get total {
    double currentTotal = 0.0;
    for (final cartItem in items.value) {
      final price = cartItem.item.price;
      final quantity = cartItem.quantity;
      currentTotal += (price * quantity);
    }
    return currentTotal;
  }

  // Menambah item ke keranjang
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

  // Menghapus item dari keranjang
  void removeItem(String itemName) {
    items.value.removeWhere((cartItem) => cartItem.item.name == itemName);
    items.notifyListeners();
    _saveCart();
  }

  // Mengubah jumlah item di keranjang
  void updateItemQuantity(String itemName, int change) {
    final existingIndex =
        items.value.indexWhere((cartItem) => cartItem.item.name == itemName);
    if (existingIndex != -1) {
      if (items.value[existingIndex].quantity + change > 0) {
        items.value[existingIndex].quantity += change;
      } else {
        removeItem(itemName); // Hapus jika jumlahnya jadi 0 atau kurang
      }
      items.notifyListeners();
      _saveCart();
    }
  }

  // Mengosongkan keranjang
  void clearCart() {
    items.value = [];
    items.notifyListeners();
    _saveCart();
  }

  // Menyimpan data keranjang ke penyimpanan lokal
  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartData = items.value.map((item) => item.toJson()).toList();
    await prefs.setString(_cartKey, json.encode(cartData));
  }

  // Memuat data keranjang dari penyimpanan lokal dengan aman
  Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartString = prefs.getString(_cartKey);

    if (cartString != null && cartString.isNotEmpty) {
      final List<dynamic> cartData = json.decode(cartString);
      
      final List<CartItem> loadedItems = cartData
          .map((data) => CartItem.tryFromJson(data as Map<String, dynamic>))
          .whereType<CartItem>() // Hanya ambil yang valid (tidak null)
          .toList();

      items.value = loadedItems;
    }
  }
}

// Instance global agar bisa diakses dari mana saja
final cartService = CartService();

