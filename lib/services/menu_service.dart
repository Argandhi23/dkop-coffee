// lib/features/menu/services/menu_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/menu_item.dart';

class MenuService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Fungsi ini HANYA mengambil data menu mentah dari Firestore.
  Future<List<MenuItem>> fetchMenuItems() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('menu_items').get();
      
      List<MenuItem> menuItems = snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        
        if (data['type'] == 'coffee') {
          return Coffee(
            name: data['name'] ?? 'Unknown Coffee',
            price: (data['price'] as num?)?.toDouble() ?? 0.0,
            imagePath: data['imagePath'] ?? 'assets/images/logo.png',
            origin: data['origin'] ?? 'Unknown',
            intensity: (data['intensity'] as num?)?.toInt() ?? 0,
            // description: data['description'] ?? 'A fine coffee blend.',
          );
        } else { // Anggap sisanya adalah 'pastry' atau 'food'
          return Pastry(
            name: data['name'] ?? 'Unknown Pastry',
            price: (data['price'] as num?)?.toDouble() ?? 0.0,
            imagePath: data['imagePath'] ?? 'assets/images/logo.png',
            mainIngredient: data['mainIngredient'] ?? 'Flour',
            isSweet: data['isSweet'] ?? false,
            // description: data['description'] ?? 'A delicious pastry.',
          );
        }
      }).toList();

      return menuItems;
    } catch (e) {
      print("Error fetching menu items: $e");
      return []; // Kembalikan daftar kosong jika terjadi error
    }
  }
}

// Instance global agar bisa diakses dari mana saja
final MenuService menuService = MenuService();