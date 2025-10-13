// lib/features/menu/presentation/screens/favorite_products_page.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/menu_item.dart'; // Sesuaikan path jika berbeda
import '../../utils/formatters.dart'; // Sesuaikan path jika berbeda
import 'detail_screen.dart'; // Sesuaikan path jika berbeda

// --- Mock Service untuk Favorit ---
// Di aplikasi sungguhan, ini akan terhubung ke Firestore atau local storage
class FavoriteService {
  // List ini hanya untuk contoh. Di produksi, Anda akan mengambil dari database.
  final ValueNotifier<List<MenuItem>> _favoriteItems = ValueNotifier([]);

  ValueNotifier<List<MenuItem>> get favoriteItems => _favoriteItems;

  void addOrRemoveFavorite(MenuItem item) {
    if (_favoriteItems.value.any((favItem) => favItem.name == item.name)) {
      _favoriteItems.value.removeWhere((favItem) => favItem.name == item.name);
    } else {
      _favoriteItems.value.add(item);
    }
    _favoriteItems.notifyListeners(); // Beri tahu pendengar bahwa data berubah
  }

  bool isFavorite(MenuItem item) {
    return _favoriteItems.value.any((favItem) => favItem.name == item.name);
  }
}

final favoriteService = FavoriteService(); // Instance tunggal service favorit

// --- Halaman Tampilan Produk Favorit ---
class FavoriteProductsPage extends StatelessWidget {
  const FavoriteProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Produk Favorit', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
      ),
      body: ValueListenableBuilder<List<MenuItem>>(
        valueListenable: favoriteService.favoriteItems,
        builder: (context, favoriteItems, child) {
          if (favoriteItems.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Anda belum menambahkan favorit.',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tambahkan item yang Anda suka!',
                    style: TextStyle(fontSize: 16, color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: favoriteItems.length,
            itemBuilder: (context, index) {
              final item = favoriteItems[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(item.imagePath, width: 70, height: 70, fit: BoxFit.cover),
                  ),
                  title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Text(formatPrice(item.price)),
                  trailing: IconButton(
                    icon: Icon(Icons.favorite, color: Theme.of(context).colorScheme.primary),
                    onPressed: () {
                      favoriteService.addOrRemoveFavorite(item); // Hapus dari favorit
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${item.name} dihapus dari favorit')),
                      );
                    },
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => DetailScreen(item: item)),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}