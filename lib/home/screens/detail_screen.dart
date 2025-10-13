// lib/features/menu/presentation/screens/detail_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:getwidget/getwidget.dart';

// Sesuaikan path import ini dengan struktur folder Anda
import '../../models/menu_item.dart';
import '../../services/cart_service.dart';
import '../../utils/formatters.dart';
import 'favorite_product_page.dart'; // <-- Import baru untuk mengakses favoriteService

class DetailScreen extends StatefulWidget {
  final MenuItem item;
  const DetailScreen({super.key, required this.item});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late double _userRating;
  int _quantity = 1;

  // Variabel _isFavorite dan SharedPreferences sudah tidak diperlukan lagi

  @override
  void initState() {
    super.initState();
    _initializeState();
  }

  void _initializeState() {
    if (widget.item is Coffee) {
      _userRating = (widget.item as Coffee).intensity.toDouble();
    } else {
      _userRating = 3.0; // Nilai default untuk item non-kopi
    }
    // Fungsi _loadFavoriteStatus() dihapus karena kita akan menggunakan ValueListenableBuilder
  }

  // --- FUNGSI FAVORIT DIPERBARUI UNTUK MENGGUNAKAN FAVORITESERVICE ---
  void _toggleFavorite() {
    // Panggil service yang sama seperti di MenuPage
    favoriteService.addOrRemoveFavorite(widget.item);
    
    final isCurrentlyFavorite = favoriteService.isFavorite(widget.item);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isCurrentlyFavorite
            ? '${widget.item.name} ditambahkan ke favorit!'
            : '${widget.item.name} dihapus dari favorit.'),
        duration: const Duration(seconds: 1),
      ),
    );
    // Tidak perlu setState() karena ValueListenableBuilder akan menangani update UI
  }

  void _updateQuantity(int change) {
    setState(() {
      if (_quantity + change >= 1) {
        _quantity += change;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GFIconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_back_ios_new, color: theme.iconTheme.color),
          type: GFButtonType.transparent,
        ),
        actions: [
          // --- IKON FAVORIT SEKARANG REAKTIF MENGGUNAKAN VALUELISTENABLEBUILDER ---
          ValueListenableBuilder<List<MenuItem>>(
            valueListenable: favoriteService.favoriteItems,
            builder: (context, favoriteItems, child) {
              final isFavorite = favoriteService.isFavorite(widget.item);
              return GFIconButton(
                onPressed: _toggleFavorite,
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : theme.iconTheme.color,
                ),
                type: GFButtonType.transparent,
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        // ... Sisa UI body Anda tidak berubah sama sekali
        child: Padding(
          padding: const EdgeInsets.only(bottom: 150),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImageHeader(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.item.name,
                      style: GoogleFonts.montserrat(fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 10),
                    Text(
                      'Description',
                      style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.item.description,
                      style: TextStyle(fontSize: 16, color: Colors.grey[600], height: 1.5),
                    ),
                    const SizedBox(height: 20),
                    if (widget.item is Coffee)
                      _buildCoffeeSpecificInfo(widget.item as Coffee),
                    const SizedBox(height: 20),
                    _buildRatingBar(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomSheet: _buildBottomBar(context),
    );
  }

  // --- SEMUA WIDGET DI BAWAH INI TIDAK BERUBAH ---

  Widget _buildImageHeader() {
    return Hero(
      tag: 'menu_item_${widget.item.name}', // Menggunakan tag yang konsisten
      child: Center(
        child: Image.asset(
          widget.item.imagePath,
          height: 300,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildCoffeeSpecificInfo(Coffee coffee) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        const SizedBox(height: 10),
        Text('Coffee Details', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          children: [
            Text('Origin: ', style: TextStyle(fontSize: 16, color: Colors.grey[700])),
            Text(coffee.origin, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildRatingBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Rate this item:', style: TextStyle(fontSize: 16, color: Colors.grey[700])),
        RatingBar.builder(
          initialRating: _userRating,
          minRating: 1,
          direction: Axis.horizontal,
          itemCount: 5,
          itemSize: 28,
          itemPadding: const EdgeInsets.symmetric(horizontal: 2.0),
          itemBuilder: (context, _) => const Icon(Icons.star, color: Colors.amber),
          onRatingUpdate: (rating) {
            setState(() => _userRating = rating);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('You rated $rating stars!'), duration: const Duration(seconds: 1)),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    final totalPrice = widget.item.price * _quantity;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0).copyWith(bottom: MediaQuery.of(context).padding.bottom + 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), spreadRadius: 2, blurRadius: 10)],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Quantity', style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.w600)),
              Row(
                children: [
                  GFIconButton(
                    onPressed: () => _updateQuantity(-1),
                    icon: const Icon(Icons.remove),
                    type: GFButtonType.outline,
                    shape: GFIconButtonShape.circle,
                  ),
                  SizedBox(
                    width: 40,
                    child: Center(child: Text('$_quantity', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
                  ),
                  GFIconButton(
                    onPressed: () => _updateQuantity(1),
                    icon: const Icon(Icons.add),
                    type: GFButtonType.solid,
                    shape: GFIconButtonShape.circle,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          GFButton(
            onPressed: () {
              cartService.addItem(widget.item, _quantity);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$_quantity × ${widget.item.name} added to your cart!')),
              );
            },
            icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
            text: 'Add to Cart - ${formatPrice(totalPrice)}',
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            blockButton: true,
            size: GFSize.LARGE,
            color: Theme.of(context).colorScheme.primary,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: GFButtonShape.pills,
          ),
        ],
      ),
    );
  }
}