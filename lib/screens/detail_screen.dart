import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:getwidget/getwidget.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Pastikan semua file ini ada dan benar
import '../models/menu_item.dart';
import '../services/cart_service.dart';
import '../utils/formatters.dart';

class DetailScreen extends StatefulWidget {
  final MenuItem item;
  const DetailScreen({super.key, required this.item});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late double _userRating;
  bool _isFavorite = false;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _initializeState();
  }

  void _initializeState() {
    if (widget.item is Coffee) {
      _userRating = (widget.item as Coffee).intensity.toDouble();
    } else {
      _userRating = 3.0;
    }
    _loadFavoriteStatus();
  }

  Future<void> _loadFavoriteStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isFavorite = prefs.getBool('favorite_${widget.item.name}') ?? false;
    });
  }

  Future<void> _toggleFavorite() async {
    final prefs = await SharedPreferences.getInstance();
    final newStatus = !_isFavorite;
    await prefs.setBool('favorite_${widget.item.name}', newStatus);
    setState(() {
      _isFavorite = newStatus;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(newStatus ? '${widget.item.name} ditambahkan ke favorit!' : '${widget.item.name} dihapus dari favorit.'),
        duration: const Duration(seconds: 1),
      ),
    );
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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: theme.iconTheme.color),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          GFIconButton(
            onPressed: _toggleFavorite,
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : theme.iconTheme.color,
            ),
            type: GFButtonType.transparent,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24.0, 0, 24.0, 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Hero(
                  tag: 'menu_item_${widget.item.name}',
                  child: Image.asset(
                    widget.item.imagePath,
                    height: 250,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                widget.item.name,
                style: GoogleFonts.montserrat(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 10),
              Text(
                'Deskripsi',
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
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildCoffeeSpecificInfo(Coffee coffee) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        const SizedBox(height: 10),
        Text('Detail Kopi', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          children: [
            Text('Asal Biji Kopi: ', style: TextStyle(fontSize: 16, color: Colors.grey[700])),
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
        Text('Beri Rating:', style: TextStyle(fontSize: 16, color: Colors.grey[700])),
        RatingBar.builder(
          initialRating: _userRating,
          minRating: 1,
          direction: Axis.horizontal,
          itemCount: 5,
          itemSize: 28,
          itemPadding: const EdgeInsets.symmetric(horizontal: 2.0),
          itemBuilder: (context, _) => const Icon(Icons.star, color: Colors.amber),
          onRatingUpdate: (rating) {
            setState(() {
              _userRating = rating;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Anda memberi rating: $rating bintang!'),
                duration: const Duration(seconds: 1),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    final totalPrice = widget.item.price * _quantity;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 10,
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Jumlah', style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.w600)),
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
                    child: Center(
                      child: Text(
                        '$_quantity',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ),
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
          // DIUBAH: Menambahkan kembali ikon keranjang pada tombol
          GFButton(
            onPressed: () {
              // Memanggil service untuk menambahkan item
              cartService.addItem(widget.item, _quantity);

              // Menampilkan notifikasi dan menutup halaman detail
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$_quantity ${widget.item.name} berhasil ditambahkan!')),
              );
              Navigator.of(context).pop();
            },
            // DITAMBAHKAN KEMBALI: Ikon keranjang belanja
            icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
            text: 'Tambah ke Keranjang - ${formatPrice(totalPrice)}',
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            blockButton: true,
            size: GFSize.LARGE,
            color: Theme.of(context).colorScheme.primary,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ],
      ),
    );
  }
}

