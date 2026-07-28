import 'package:flutter/material.dart';

class DetailProdukPage extends StatelessWidget {
  final Map<String, dynamic> product;

  // Konstruktor disederhanakan
  const DetailProdukPage({
    super.key, 
    required this.product,
  });

  // Fungsi format Rupiah internal
  String _formatRupiah(dynamic price) {
    final number = num.tryParse(price.toString()) ?? 0;
    return "Rp${number.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}";
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryBrown = const Color(0xFF5D4037);
    final Color bgColor = const Color(0xFFFDF9F3);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: primaryBrown,
        elevation: 0,
        automaticallyImplyLeading: false, 
        centerTitle: true, // <--- TAMBAHKAN INI UNTUK MEMBUAT TEKS KE TENGAH
        title: Text(
          product['name'] ?? '',
          style: const TextStyle(
            color: Colors.white, 
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gambar Produk
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: product['image_url'] != null && product['image_url'].toString().isNotEmpty
                    ? Image.network(
                        product['image_url'],
                        width: double.infinity,
                        height: 240,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildPlaceholder(),
                      )
                    : _buildPlaceholder(),
              ),
              const SizedBox(height: 20),
              
              // Nama Produk
              Text(
                product['name'] ?? '',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              
              // Harga Produk
              Text(
                _formatRupiah(product['price']),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: primaryBrown,
                ),
              ),
              const SizedBox(height: 16),
              
              // Deskripsi Produk
              Text(
                product['description'] ?? 'Tidak ada deskripsi.',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        color: bgColor,
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Text(
                  "Kembali ke Beranda",
                  style: TextStyle(
                    color: primaryBrown,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: double.infinity,
      height: 240,
      color: Colors.grey[300],
      child: const Icon(Icons.bakery_dining, size: 80, color: Colors.grey),
    );
  }
}