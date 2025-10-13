import 'package:flutter/material.dart';
import '../../models/menu_item.dart';
import 'detail_screen.dart';
import '../../utils/formatters.dart';

class SearchPage extends StatefulWidget {
  // Menerima daftar item dari halaman sebelumnya
  final List<MenuItem> allItems;
  const SearchPage({super.key, required this.allItems});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  List<MenuItem> _searchResults = [];

  @override
  void initState() {
    super.initState();
    // Awalnya, tampilkan semua item
    _searchResults = widget.allItems;
  }

  void _onSearchChanged(String query) {
    setState(() {
      if (query.isEmpty) {
        _searchResults = widget.allItems;
      } else {
        _searchResults = widget.allItems
            .where((item) =>
                item.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          onChanged: _onSearchChanged,
          decoration: const InputDecoration(
            hintText: 'Cari kopi atau makanan...',
            border: InputBorder.none,
          ),
        ),
      ),
      body: _searchResults.isEmpty
          ? _buildEmptyState()
          : _buildSearchResults(),
    );
  }
  
  // Sisa UI tidak berubah
  Widget _buildEmptyState() {
     return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Produk tidak ditemukan',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    return ListView.builder(
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final item = _searchResults[index];
        return ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(item.imagePath, width: 50, height: 50, fit: BoxFit.cover),
          ),
          title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(formatPrice(item.price)),
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (context) => DetailScreen(item: item),
            ));
          },
        );
      },
    );
  }
}