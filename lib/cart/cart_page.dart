import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import '../services/cart_service.dart';
import '../utils/formatters.dart';
import '../profile/services/order_service.dart';
import '../profile/screens/order_history.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});
  
  // --- FUNGSI BARU UNTUK CHECKOUT ---
  Future<void> _checkout(BuildContext context) async {
    // Ambil data sebelum dialog ditutup
    final itemsToOrder = List<CartItem>.from(cartService.items.value);
    final totalOrder = cartService.total;
    
    // Tutup dialog konfirmasi terlebih dahulu
    Navigator.of(context).pop(); 

    try {
      // 1. Simpan pesanan ke Firestore
      await orderService.createOrder(itemsToOrder, totalOrder);

      // 2. Kosongkan keranjang lokal
      cartService.clearCart();

      // 3. Tampilkan pesan sukses dan navigasi
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pesanan berhasil dibuat!'), backgroundColor: Colors.green),
        );
        // Langsung arahkan ke halaman riwayat pesanan
        Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderHistoryPage()));
      }
    } catch (e) {
      if(context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuat pesanan: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Keranjang Saya', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: ValueListenableBuilder<List<CartItem>>(
        valueListenable: cartService.items,
        builder: (context, cartItems, child) {
          if (cartItems.isEmpty) {
            return _buildEmptyCart(context);
          }
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  itemCount: cartItems.length,
                  itemBuilder: (context, index) {
                    final cartItem = cartItems[index];
                    return _buildCartItemTile(context, cartItem);
                  },
                ),
              ),
              _buildSummaryAndCheckout(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyCart(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            'assets/animations/empty_cart.json',
            width: 250,
          ),
          const SizedBox(height: 24),
          Text(
            'Keranjangmu masih kosong',
            style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: Text(
              'Mulai isi dengan kopi dan makanan favoritmu!',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItemTile(BuildContext context, CartItem cartItem) {
    return GFListTile(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      avatar: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.asset(cartItem.item.imagePath, width: 70, height: 70, fit: BoxFit.cover),
      ),
      title: Text(cartItem.item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      subTitle: Text(formatPrice(cartItem.item.price)),
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GFIconButton(
            onPressed: () => cartService.updateItemQuantity(cartItem.item.name, -1),
            icon: const Icon(Icons.remove, size: 16),
            type: GFButtonType.outline,
            shape: GFIconButtonShape.circle,
            size: GFSize.SMALL,
          ),
          SizedBox(
            width: 35,
            child: Center(child: Text('${cartItem.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
          ),
          GFIconButton(
            onPressed: () => cartService.updateItemQuantity(cartItem.item.name, 1),
            icon: const Icon(Icons.add, size: 16),
            shape: GFIconButtonShape.circle,
            size: GFSize.SMALL,
            color: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryAndCheckout(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Harga', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.w600)),
              ValueListenableBuilder<List<CartItem>>(
                valueListenable: cartService.items,
                builder: (context, items, child) {
                  return Text(
                    formatPrice(cartService.total),
                    style: GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          GFButton(
            onPressed: () {
              if (cartService.items.value.isEmpty) return;
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text('Konfirmasi Pesanan'),
                    content: Text('Anda akan memesan dengan total ${formatPrice(cartService.total)}. Lanjutkan?'),
                    actions: <Widget>[
                      TextButton(
                        child: const Text('Batal'),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      TextButton(
                        child: const Text('Ya, Pesan Sekarang'),
                        onPressed: () => _checkout(context),
                      ),
                    ],
                  );
                },
              );
            },
            text: 'Checkout Sekarang',
            textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            blockButton: true,
            size: GFSize.LARGE,
            color: Theme.of(context).colorScheme.primary,
            icon: const Icon(Icons.shopping_bag_outlined, color: Colors.white),
          ),
        ],
      ),
    );
  }
}