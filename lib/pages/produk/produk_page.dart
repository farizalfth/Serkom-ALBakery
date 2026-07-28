import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../services/cart_service.dart';
import 'detail_produk_page.dart';

class ProdukPage extends StatefulWidget {
  const ProdukPage({super.key});

  @override
  State<ProdukPage> createState() => _ProdukPageState();
}

class _ProdukPageState extends State<ProdukPage> {
  List<Map<String, dynamic>> _allProducts = [];
  List<Map<String, dynamic>> _filteredProducts = [];
  bool _isLoading = true;
  String _searchQuery = "";
  String _sortBy = "Default";

  final Color primaryBrown = const Color(0xFF5D4037); // Coklat Elegan
  final Color accentBrown = const Color(0xFF8D6E63);
  final Color bgColor = const Color(0xFFFDF9F3); // Cream Lembut

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  String _formatRupiah(dynamic price) {
    final number = num.tryParse(price.toString()) ?? 0;
    return "Rp${number.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}";
  }

  Future<void> _fetchProducts() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final data = await SupabaseService().getProducts();
      if (mounted) {
        setState(() {
          _allProducts = data;
          _isLoading = false;
          _runFilter();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showSnackBar("Gagal mengambil data: $e", Colors.redAccent);
      }
    }
  }

  void _runFilter() {
    List<Map<String, dynamic>> results = List.from(_allProducts);

    // Filter Pencarian
    if (_searchQuery.isNotEmpty) {
      results = results.where((p) {
        final name = p['name'].toString().toLowerCase();
        return name.contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // Sorting Harga
    if (_sortBy == "Murah") {
      results.sort((a, b) => (a['price'] as num).compareTo(b['price'] as num));
    } else if (_sortBy == "Mahal") {
      results.sort((a, b) => (b['price'] as num).compareTo(a['price'] as num));
    }

    setState(() {
      _filteredProducts = results;
    });
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w500)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(15),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          "AL Bakery Collection",
          style: TextStyle(
            fontWeight: FontWeight.w800, 
            color: primaryBrown,
            letterSpacing: 0.5
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: _fetchProducts,
            icon: Icon(Icons.refresh_rounded, color: primaryBrown),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          const SizedBox(height: 5),
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator(color: primaryBrown))
                : _filteredProducts.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
                        physics: const BouncingScrollPhysics(),
                        itemCount: _filteredProducts.length,
                        itemBuilder: (context, index) =>
                            _buildModernProductCard(_filteredProducts[index]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: primaryBrown.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: TextField(
                onChanged: (val) {
                  _searchQuery = val;
                  _runFilter();
                },
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded, color: accentBrown),
                  hintText: "Cari kelezatan hari ini...",
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _showSortSheet,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: primaryBrown,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: primaryBrown.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(Icons.swap_vert_rounded, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernProductCard(Map<String, dynamic> item) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailProdukPage(product: item),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 18),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            // Image Section
            Hero(
              tag: 'prod_${item['id']}',
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  image: DecorationImage(
                    image: NetworkImage(item['image_url'] ?? ''),
                    fit: BoxFit.cover,
                  ),
                ),
                child: item['image_url'] == null 
                  ? const Icon(Icons.bakery_dining_rounded, size: 40, color: Colors.grey)
                  : null,
              ),
            ),
            const SizedBox(width: 16),
            // Text Section
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['name'] ?? 'Produk',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item['categories'] != null ? item['categories']['name'] : 'Freshly Baked',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatRupiah(item['price']),
                    style: TextStyle(
                      color: primaryBrown,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            // Action Button
            Material(
              color: primaryBrown.withOpacity(0.08),
              borderRadius: BorderRadius.circular(15),
              child: InkWell(
                borderRadius: BorderRadius.circular(15),
                onTap: () {
                  CartService().addToCart(item);
                  _showSnackBar("${item['name']} ditambah ke keranjang", primaryBrown);
                },
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Icon(Icons.add_rounded, color: primaryBrown, size: 28),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Urutkan Berdasarkan",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            _sortTile("Default", Icons.grid_view_rounded),
            _sortTile("Murah", Icons.trending_down_rounded),
            _sortTile("Mahal", Icons.trending_up_rounded),
          ],
        ),
      ),
    );
  }

  Widget _sortTile(String title, IconData icon) {
    bool isSelected = _sortBy == title;
    return ListTile(
      leading: Icon(icon, color: isSelected ? primaryBrown : Colors.grey),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? primaryBrown : Colors.black87,
        ),
      ),
      trailing: isSelected ? Icon(Icons.check_circle, color: primaryBrown) : null,
      onTap: () {
        setState(() => _sortBy = title);
        _runFilter();
        Navigator.pop(context);
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cookie_outlined, size: 100, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            "Waduh, rotinya belum ketemu...",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _searchQuery = "";
                _sortBy = "Default";
              });
              _fetchProducts();
            },
            child: Text("Lihat Semua Produk", style: TextStyle(color: primaryBrown, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}