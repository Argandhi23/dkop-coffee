// lib/features/menu/presentation/screens/menu_page.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Sesuaikan path import ini dengan struktur folder Anda
import '../../models/menu_item.dart';
import 'detail_screen.dart';
import '../../utils/formatters.dart';
import 'search_page.dart';
import 'favorite_product_page.dart'; // <-- Import halaman favorit baru

class MenuPage extends StatefulWidget {
  final Future<List<MenuItem>> menuItemsFuture;
  const MenuPage({super.key, required this.menuItemsFuture});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Menu', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          // --- Ubah ikon dan fungsionalitas di sini ---
          IconButton(
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const FavoriteProductsPage(), // Navigasi ke halaman favorit
              ));
            },
            icon: Icon(Icons.favorite_outline, color: Theme.of(context).iconTheme.color), // Icon hati kosong
          ),
          // --- END Perubahan ---
        ],
      ),
      body: FutureBuilder<List<MenuItem>>(
        future: widget.menuItemsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Gagal memuat menu: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Menu tidak tersedia.'));
          }

          final allItems = snapshot.data!;
          final filteredItems = _selectedCategory == 'All'
              ? allItems
              : allItems.where((item) {
                  if (_selectedCategory == 'Coffee') return item is Coffee;
                  if (_selectedCategory == 'Food') return item is Pastry;
                  return false;
                }).toList();

          return _buildMenuContent(context, allItems, filteredItems);
        },
      ),
    );
  }

  Widget _buildMenuContent(BuildContext context, List<MenuItem> allItems, List<MenuItem> filteredItems) {
    final categories = ['All', 'Coffee', 'Food'];

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Our Food',
                style: GoogleFonts.montserrat(color: Colors.grey[600], fontSize: 16),
              ),
              Text(
                'Special For You',
                style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: 32),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _buildSearchBar(context, allItems),
        const SizedBox(height: 24),
        _buildFilterChips(categories),
        const SizedBox(height: 24),
        _buildMenuGrid(context, filteredItems),
        const SizedBox(height: 20),
      ],
    );
  }
  
  Widget _buildSearchBar(BuildContext context, List<MenuItem> allItems) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => SearchPage(allItems: allItems),
        ));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark 
              ? Colors.grey[850] 
              : Colors.grey[200],
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            Icon(Icons.search, color: Colors.grey[600]),
            const SizedBox(width: 12),
            Text('Search Your Menus...', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips(List<String> categories) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = _selectedCategory == category;
          return ChoiceChip(
            label: Text(category),
            selected: isSelected,
            onSelected: (selected) {
              if (selected) {
                setState(() => _selectedCategory = category);
              }
            },
            selectedColor: Theme.of(context).colorScheme.primary,
            labelStyle: TextStyle(
              fontWeight: FontWeight.bold,
              color: isSelected
                  ? Theme.of(context).colorScheme.onPrimary
                  : Theme.of(context).textTheme.bodyLarge?.color,
            ),
            backgroundColor: Theme.of(context).cardColor,
            shape: StadiumBorder(
              side: isSelected ? BorderSide.none : BorderSide(color: Colors.grey.shade300)
            ),
            showCheckmark: false,
          );
        },
      ),
    );
  }

  Widget _buildMenuGrid(BuildContext context, List<MenuItem> items) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.72,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _buildMenuItemCard(context, item);
      },
    );
  }

  // --- Perbarui _buildMenuItemCard untuk menambahkan tombol favorit ---
  Widget _buildMenuItemCard(BuildContext context, MenuItem item) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => DetailScreen(item: item)),
        );
      },
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 4,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack( // Gunakan Stack untuk menempatkan ikon favorit di atas gambar
                children: [
                  Hero(
                    tag: 'menu_item_${item.name}',
                    child: Image.asset(
                      item.imagePath,
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: ValueListenableBuilder<List<MenuItem>>(
                      valueListenable: favoriteService.favoriteItems,
                      builder: (context, favoriteItems, child) {
                        final isFavorite = favoriteService.isFavorite(item);
                        return IconButton(
                          icon: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? Theme.of(context).colorScheme.primary : Colors.white,
                            size: 24,
                          ),
                          onPressed: () {
                            favoriteService.addOrRemoveFavorite(item);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(isFavorite
                                    ? '${item.name} dihapus dari favorit.'
                                    : '${item.name} ditambahkan ke favorit.'),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatPrice(item.price),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}