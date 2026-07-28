import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart'; // Import geolocator
import '../services/cart_service.dart';
import 'checkout_page.dart';

class KeranjangPage extends StatefulWidget {
  const KeranjangPage({super.key});

  @override
  State<KeranjangPage> createState() => _KeranjangPageState();
}

class _KeranjangPageState extends State<KeranjangPage> {
  List<Map<String, dynamic>> get _cartItems => CartService().items;

  // --- LOGIKA ONGKIR REAL ---
  final double adminLat = -7.766338;
  final double adminLng = 110.3428084;
  final int hargaPerKm = 7000;

  int _ongkir = 0;
  double _jarak = 0.0;
  bool _isCalculating = true;

  @override
  void initState() {
    super.initState();
    CartService().addListener(_refreshData);
    _hitungOngkirReal(); // Hitung ongkir saat halaman dibuka
  }

  @override
  void dispose() {
    CartService().removeListener(_refreshData);
    super.dispose();
  }

  void _refreshData() {
    if (mounted) setState(() {});
  }

  // Fungsi menghitung jarak dan biaya
  Future<void> _hitungOngkirReal() async {
    setState(() => _isCalculating = true);
    try {
      // 1. Cek permission & ambil lokasi user
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // 2. Hitung jarak (hasil dalam meter)
      double distanceInMeters = Geolocator.distanceBetween(
        adminLat,
        adminLng,
        position.latitude,
        position.longitude,
      );

      // 3. Konversi ke KM dan hitung biaya
      double distanceInKm = distanceInMeters / 1000;

      setState(() {
        _jarak = distanceInKm;
        _ongkir = (distanceInKm * hargaPerKm).round();
        // Minimal ongkir jika jarak sangat dekat (misal di bawah 1km tetap dihitung 1km)
        if (_ongkir < hargaPerKm) _ongkir = hargaPerKm;
        _isCalculating = false;
      });
    } catch (e) {
      debugPrint("Error hitung ongkir: $e");
      setState(() {
        _ongkir = 10000; // Fallback ongkir jika GPS error
        _isCalculating = false;
      });
    }
  }

  int get subtotal {
    return _cartItems.fold(0, (sum, item) {
      int price = int.tryParse(item['price'].toString()) ?? 0;
      return sum + (price * (item['qty'] as int));
    });
  }

  String formatRupiah(int amount) {
    return "Rp${amount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}";
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryBrown = Color(0xFF5D4037);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF9F3),
      appBar: AppBar(
        title: const Text(
          "Keranjang Belanja",
          style: TextStyle(fontWeight: FontWeight.bold, color: primaryBrown),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: _hitungOngkirReal,
            icon: const Icon(Icons.refresh, color: primaryBrown),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _cartItems.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _cartItems.length,
                    itemBuilder: (context, index) =>
                        _buildCartItem(_cartItems[index], index, primaryBrown),
                  ),
          ),
          if (_cartItems.isNotEmpty) _buildPaymentSummary(primaryBrown),
        ],
      ),
    );
  }

  Widget _buildPaymentSummary(Color color) {
    return Container(
      padding: const EdgeInsets.fromLTRB(25, 20, 25, 35),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20),
        ],
      ),
      child: Column(
        children: [
          _buildRow("Subtotal", formatRupiah(subtotal)),
          const SizedBox(height: 10),

          // Row Ongkir dengan informasi Jarak
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Ongkos Kirim", style: TextStyle(fontSize: 14)),
                  Text(
                    _isCalculating
                        ? "Menghitung jarak..."
                        : "Jarak: ${_jarak.toStringAsFixed(1)} km",
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
              _isCalculating
                  ? const SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      formatRupiah(_ongkir),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
            ],
          ),

          const Divider(height: 30),
          _buildRow(
            "Total Pembayaran",
            formatRupiah(subtotal + _ongkir),
            isBold: true,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 0,
              ),
              onPressed: _isCalculating
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CheckoutPage(
                            subtotal: subtotal, // pastikan ini int
                            ongkir: _ongkir, // pastikan ini int
                          ),
                        ),
                      );
                    },
              child: Text(
                _isCalculating
                    ? "Menghitung Ongkir..."
                    : "Lanjutkan Pembayaran",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget Helper (EmptyState, CartItem, Row, QtyBtn tetap sama seperti sebelumnya)
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_basket_outlined,
            size: 100,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 20),
          const Text(
            "Wah, keranjangmu masih kosong!",
            style: TextStyle(
              color: Colors.grey,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(Map<String, dynamic> item, int index, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Container(
              width: 80,
              height: 80,
              color: Colors.grey[50],
              child: (item['image_url'] != null && item['image_url'] != "")
                  ? Image.network(
                      item['image_url'],
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) =>
                          const Icon(Icons.broken_image, color: Colors.grey),
                    )
                  : const Icon(
                      Icons.bakery_dining,
                      size: 40,
                      color: Colors.grey,
                    ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  formatRupiah(int.parse(item['price'].toString())),
                  style: TextStyle(color: color, fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.redAccent,
                  size: 20,
                ),
                onPressed: () => CartService().removeItem(index),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _buildQtyBtn(
                    Icons.remove,
                    () => CartService().updateQuantity(index, item['qty'] - 1),
                  ),
                  Container(
                    width: 30,
                    alignment: Alignment.center,
                    child: Text(
                      "${item['qty']}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  _buildQtyBtn(
                    Icons.add,
                    () => CartService().updateQuantity(index, item['qty'] + 1),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 18 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 18 : 14,
            fontWeight: FontWeight.bold,
            color: isBold ? const Color(0xFF5D4037) : Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildQtyBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 16, color: Colors.black54),
      ),
    );
  }
}
