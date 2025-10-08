import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:getwidget/getwidget.dart';

// Pastikan semua file ini ada dan benar
import '../models/menu_item.dart';
import '../services/cart_service.dart';
import '../utils/formatters.dart';
import 'cart_page.dart';
import 'detail_screen.dart';
import 'menu_page.dart';
import 'profile_page.dart';
import 'webview_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _widgetOptions = <Widget>[
    const HomeTab(),
    const MenuPage(),
    const CartPage(),
    const ProfilePage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _widgetOptions,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: <BottomNavigationBarItem>[
          const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          const BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'Menu'),
          // DIUBAH: Menggunakan Stack untuk memastikan ikon selalu terlihat
          BottomNavigationBarItem(
            icon: ValueListenableBuilder<List<CartItem>>(
              valueListenable: cartService.items,
              builder: (context, cartItems, child) {
                // Tentukan ikon berdasarkan kondisi keranjang
                final icon = Icon(
                  cartItems.isEmpty ? Icons.shopping_cart_outlined : Icons.shopping_cart,
                );

                // Jika keranjang kosong, hanya tampilkan ikon
                if (cartItems.isEmpty) {
                  return icon;
                }

                // Jika ada item, tumpuk ikon dengan badge notifikasi
                return Stack(
                  clipBehavior: Clip.none, // Izinkan badge keluar dari batas ikon
                  children: [
                    icon, // Ikon keranjang sebagai dasar
                    Positioned(
                      top: -4,
                      right: -8,
                      child: GFBadge(
                        text: cartItems.length.toString(),
                        shape: GFBadgeShape.circle,
                        size: GFSize.SMALL,
                      ),
                    ),
                  ],
                );
              },
            ),
            label: 'Cart',
          ),
          const BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: _buildHeader(context),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _buildSearchBar(context),
              ),
              const SizedBox(height: 24),
              _buildTopOfWeekList(context),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                     _buildPromotionCard(context),
                    const SizedBox(height: 24),
                    Text('Foods for You', style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    _buildFoodList(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Selamat Datang!', style: GoogleFonts.montserrat(fontSize: 24, fontWeight: FontWeight.bold)),
            Text('Temukan kopi favoritmu di sini.', style: TextStyle(color: Colors.grey[600])),
          ],
        ),
        SizedBox(
          height: 50,
          width: 50,
          child: Lottie.asset(
            'assets/animations/coffee_animation.json',
            fit: BoxFit.contain,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Cari kopi atau makanan...',
        prefixIcon: const Icon(Icons.search, color: Colors.grey),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.dark ? Colors.grey[800] : Colors.grey[200],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
  
  Widget _buildTopOfWeekList(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text('Top of Week', style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 16),
        CarouselSlider.builder(
          itemCount: coffeeList.length,
          itemBuilder: (context, index, realIndex) {
            final coffee = coffeeList[index];
            return _buildItemCard(context, coffee);
          },
          options: CarouselOptions(
            height: 250,
            autoPlay: true,
            enlargeCenterPage: true,
            viewportFraction: 0.55,
            aspectRatio: 1.0,
            autoPlayInterval: const Duration(seconds: 4),
          ),
        ),
      ],
    );
  }

  Widget _buildPromotionCard(BuildContext context) {
    final promoItem = coffeeList[0];
    return InkWell(
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => const WebViewScreen(url: 'https://id.wikipedia.org/wiki/Kopi'),
        ));
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.5),
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Artikel Pilihan',
                    style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('Kopi Asli Indonesia yang Mendunia'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                       Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => const WebViewScreen(url: 'https://id.wikipedia.org/wiki/Kopi'),
                      ));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Baca Sekarang'),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(promoItem.imagePath, width: 90, height: 90, fit: BoxFit.cover),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemCard(BuildContext context, MenuItem item) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => DetailScreen(item: item),
        ));
      },
      child: Card(
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Hero(
                tag: 'home_item_${item.name}',
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16.0)),
                  child: Image.asset(
                    item.imagePath,
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                ),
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
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFoodList(BuildContext context) {
    return SizedBox(
      height: 220,
      child: ListView.separated(
        separatorBuilder: (context, index) => const SizedBox(width: 16),
        scrollDirection: Axis.horizontal,
        itemCount: pastryList.length,
        itemBuilder: (context, index) {
          return SizedBox(
            width: 150,
            child: _buildItemCard(context, pastryList[index]),
          );
        },
      ),
    );
  }
}

