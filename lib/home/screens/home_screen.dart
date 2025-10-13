// lib/features/home/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:getwidget/getwidget.dart';

// Sesuaikan path import ini dengan struktur proyek Anda
import '../../models/menu_item.dart';
import '../../services/cart_service.dart';
import '../../services/menu_service.dart';
import '../../utils/formatters.dart';
import '../../cart/cart_page.dart';
import 'detail_screen.dart';
import 'menu_page.dart';
import '../../profile/screens/profile_page.dart';
import '../../webview/webview_screen.dart';
import 'search_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  // State untuk menyimpan proses loading data
  late Future<List<MenuItem>> _menuItemsFuture;

  @override
  void initState() {
    super.initState();
    // Panggil fungsi untuk mengambil data menu saat halaman pertama kali dibuka
    _menuItemsFuture = menuService.fetchMenuItems();
    // Setelah data menu berhasil diambil, muat data keranjang
    _menuItemsFuture.then((menuItems) {
      if (menuItems.isNotEmpty) {
        cartService.loadCart(menuItems);
      }
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Daftar halaman/widget untuk BottomNavBar
    final List<Widget> widgetOptions = <Widget>[
      HomeTab(menuItemsFuture: _menuItemsFuture), // Kirim Future ke HomeTab
      MenuPage(menuItemsFuture: _menuItemsFuture), // Kirim Future ke MenuPage
      const CartPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: widgetOptions,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: <BottomNavigationBarItem>[
          const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          const BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'Menu'),
          BottomNavigationBarItem(
            icon: ValueListenableBuilder<List<CartItem>>(
              valueListenable: cartService.items,
              builder: (context, cartItems, child) {
                final icon = Icon(cartItems.isEmpty ? Icons.shopping_cart_outlined : Icons.shopping_cart);
                if (cartItems.isEmpty) return icon;
                return Badge(
                  label: Text(cartItems.length.toString()),
                  child: icon,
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

// --- KODE HomeTab TIDAK PERLU DIUBAH, SUDAH BENAR ---
class HomeTab extends StatelessWidget {
  final Future<List<MenuItem>> menuItemsFuture;
  const HomeTab({super.key, required this.menuItemsFuture});

  @override
  Widget build(BuildContext context) {
    // ... Seluruh kode HomeTab Anda tetap sama, tidak perlu diubah.
    // ... Cukup salin dari file lama Anda jika perlu.
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<List<MenuItem>>(
          future: menuItemsFuture,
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
            final coffeeList = allItems.whereType<Coffee>().toList();
            final pastryList = allItems.whereType<Pastry>().toList();

            return RefreshIndicator(
              onRefresh: () async {
                // Logika refresh bisa ditambahkan di sini, misalnya memanggil ulang fetch
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: _buildHeader(context),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: _buildSearchBar(context, allItems),
                    ),
                    const SizedBox(height: 24),
                    _buildTopOfWeekList(context, coffeeList),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildPromotionCard(context, coffeeList),
                          const SizedBox(height: 24),
                          Text('Foods for You', style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 16),
                          _buildFoodList(context, pastryList),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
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
            Text('Welcome!', style: GoogleFonts.montserrat(fontSize: 24, fontWeight: FontWeight.bold)),
            Text('Find your favorite coffee here.', style: TextStyle(color: Colors.grey[600])),
          ],
        ),
        SizedBox(
          height: 50,
          width: 50,
          child: Lottie.asset('assets/animations/coffee_animation.json', fit: BoxFit.contain),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context, List<MenuItem> allItems) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(builder: (context) => SearchPage(allItems: allItems)));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark ? Colors.grey[800] : Colors.grey[200],
          borderRadius: BorderRadius.circular(30.0),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: Colors.grey),
            const SizedBox(width: 8),
            Text('Search for coffee or food...', style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  Widget _buildTopOfWeekList(BuildContext context, List<Coffee> coffees) {
    if (coffees.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text('Top of the Week', style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 16),
        CarouselSlider.builder(
          itemCount: coffees.length,
          itemBuilder: (context, index, realIndex) {
            final coffee = coffees[index];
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

  Widget _buildPromotionCard(BuildContext context, List<Coffee> coffees) {
    if (coffees.isEmpty) return const SizedBox.shrink();
    final promoItem = coffees[0];

    return InkWell(
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => const WebViewScreen(url: 'https://www.goodnewsfromindonesia.id/2023/05/29/kopi-kopi-asli-indonesia-yang-mendunia-dan-diakui-berkualitas'),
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
                  Text('Featured Article', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Indonesian Coffee Recognized Worldwide'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => const WebViewScreen(url: 'https://www.goodnewsfromindonesia.id/2023/05/29/kopi-kopi-asli-indonesia-yang-mendunia-dan-diakui-berkualitas'),
                      ));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    ),
                    child: const Text('Read Now'),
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
                  child: Image.asset(item.imagePath, fit: BoxFit.cover, width: double.infinity),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(formatPrice(item.price), style: TextStyle(color: Colors.grey[700])),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFoodList(BuildContext context, List<Pastry> pastries) {
    if (pastries.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 220,
      child: ListView.separated(
        separatorBuilder: (context, index) => const SizedBox(width: 16),
        scrollDirection: Axis.horizontal,
        itemCount: pastries.length,
        itemBuilder: (context, index) {
          return SizedBox(
            width: 150,
            child: _buildItemCard(context, pastries[index]),
          );
        },
      ),
    );
  }
}