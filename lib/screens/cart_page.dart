import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import '../services/cart_service.dart';
import '../utils/formatters.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Keranjang Saya', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
        centerTitle: true,
        automaticallyImplyLeading: false, // Menghilangkan tombol kembali
      ),
      body: ValueListenableBuilder<List<CartItem>>(
        valueListenable: cartService.items,
        builder: (context, cartItems, child) {
          if (cartItems.isEmpty) {
            return _buildEmptyCart(context);
          } else {
            return _buildCartContent(context, cartItems);
          }
        },
      ),
    );
  }

  Widget _buildEmptyCart(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset('assets/animations/empty_cart.json', height: 200),
            const SizedBox(height: 24),
            Text(
              'Keranjangmu masih kosong',
              style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              'Yuk, cari kopi atau makanan favoritmu untuk ditambahkan!',
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartContent(BuildContext context, List<CartItem> cartItems) {
    // DIUBAH: Menggunakan getter 'total' yang benar dari cartService
    final subtotal = cartService.total;
    const shippingCost = 15000.0;
    final total = subtotal + shippingCost;

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            itemCount: cartItems.length,
            itemBuilder: (context, index) {
              final item = cartItems[index];
              return _buildCartItemCard(context, item);
            },
          ),
        ),
        _buildSummary(context, subtotal, shippingCost, total),
      ],
    );
  }

  Widget _buildCartItemCard(BuildContext context, CartItem cartItem) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              // DIUBAH: Menggunakan properti 'item' yang benar
              child: Image.asset(cartItem.item.imagePath, width: 80, height: 80, fit: BoxFit.cover),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // DIUBAH: Menggunakan properti 'item' yang benar
                  Text(cartItem.item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  // DIUBAH: Menggunakan properti 'item' yang benar
                  Text(formatPrice(cartItem.item.price), style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            Row(
              children: [
                GFIconButton(
                  // DIUBAH: Memanggil fungsi updateItemQuantity dengan parameter nama item
                  onPressed: () => cartService.updateItemQuantity(cartItem.item.name, -1),
                  icon: const Icon(Icons.remove, size: 16),
                  type: GFButtonType.outline,
                  shape: GFIconButtonShape.circle,
                  size: GFSize.SMALL,
                ),
                SizedBox(
                  width: 30,
                  child: Center(child: Text('${cartItem.quantity}', style: const TextStyle(fontWeight: FontWeight.bold))),
                ),
                GFIconButton(
                  // DIUBAH: Memanggil fungsi updateItemQuantity dengan parameter nama item
                  onPressed: () => cartService.updateItemQuantity(cartItem.item.name, 1),
                  icon: const Icon(Icons.add, size: 16),
                  shape: GFIconButtonShape.circle,
                  size: GFSize.SMALL,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary(BuildContext context, double subtotal, double shippingCost, double total) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subtotal', style: TextStyle(fontSize: 16)),
              Text(formatPrice(subtotal), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Ongkos Kirim', style: TextStyle(fontSize: 16)),
              Text(formatPrice(shippingCost), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
          const Divider(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(formatPrice(total), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 24),
          GFButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Fitur checkout belum tersedia!'))
              );
            },
            text: 'Lanjutkan ke Pembayaran',
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            blockButton: true,
            size: GFSize.LARGE,
            color: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }
}

