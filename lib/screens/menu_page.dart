import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:getwidget/getwidget.dart'; // DITAMBAHKAN: Untuk Tombol & Notifikasi

// Pastikan semua file ini ada dan benar
import '../models/menu_item.dart';
import '../services/cart_service.dart'; // DITAMBAHKAN: Logika untuk keranjang
import '../utils/formatters.dart';
import 'detail_screen.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Menu', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
              SizedBox(
                height: 40,
                width: 40,
                child: Lottie.asset('assets/animations/coffee_animation.json'),
              ),
            ],
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          bottom: TabBar(
            labelColor: theme.colorScheme.primary,
            unselectedLabelColor: Colors.grey,
            indicatorColor: theme.colorScheme.primary,
            tabs: const [
              Tab(text: 'Kopi'),
              Tab(text: 'Makanan'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildMenuGrid(context, coffeeList),
            _buildMenuGrid(context, pastryList),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuGrid(BuildContext context, List<MenuItem> items) {
    return GridView.builder(
      padding: const EdgeInsets.all(16.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.68, // Rasio disesuaikan untuk tombol baru
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _MenuItemGridCard(item: item);
      },
    );
  }
}

// DIUBAH: Kartu item menu sekarang lebih fungsional dan menarik
class _MenuItemGridCard extends StatelessWidget {
  final MenuItem item;
  const _MenuItemGridCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias, // Memastikan konten menghormati border
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => DetailScreen(item: item),
                ));
              },
              child: Hero(
                tag: 'menu_item_${item.name}',
                child: Image.asset(item.imagePath, fit: BoxFit.cover),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Text(
              item.name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Text(
              formatPrice(item.price),
              style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            // DITAMBAHKAN: Tombol fungsional untuk menambah ke keranjang
            child: GFButton(
              onPressed: () {
                // Memanggil service untuk menambahkan item
                cartService.addItem(item, 1);
                
                // Menampilkan notifikasi feedback kepada pengguna
                GFToast.showToast(
                  '${item.name} ditambahkan ke keranjang!',
                  context,
                  toastPosition: GFToastPosition.BOTTOM,
                  backgroundColor: Colors.black.withOpacity(0.8),
                  textStyle: const TextStyle(color: Colors.white),
                );
              },
              text: "Tambah",
              icon: const Icon(Icons.add_shopping_cart, size: 16, color: Colors.white),
              size: GFSize.SMALL,
              color: Theme.of(context).colorScheme.primary,
              fullWidthButton: true,
            ),
          ),
        ],
      ),
    );
  }
}

