import 'package:flutter/material.dart';
import '../services/pesanan_service.dart';

class NotifikasiPage extends StatelessWidget {
  const NotifikasiPage({super.key});

  // Fungsi Format Rupiah
  String formatRupiah(int amount) {
    return "Rp${amount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}";
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryBrown = Color(0xFF5D4037);
    final history = PesananService().history;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF9F3),
      appBar: AppBar(
        title: const Text("Notifikasi & Pesanan", 
            style: TextStyle(fontWeight: FontWeight.bold, color: primaryBrown)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        // --- 1. MENGHILANGKAN TOMBOL BACK ---
        automaticallyImplyLeading: false, 
      ),
      body: Column(
        children: [
          // Bagian Daftar Pesanan (Scrollable)
          Expanded(
            child: history.isEmpty
                ? const Center(child: Text("Belum ada riwayat pesanan."))
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final order = history[index];
                      return _buildOrderCard(order, primaryBrown);
                    },
                  ),
          ),

          // --- 2. TOMBOL KEMBALI KE BERANDA (TENGAH BAWAH) ---
          Padding(
            padding: const EdgeInsets.only(bottom: 30, top: 10),
            child: Center(
              child: GestureDetector(
                onTap: () {
                  // Navigasi ke rute '/main' (Home) dan hapus tumpukan halaman
                  Navigator.pushNamedAndRemoveUntil(context, '/main', (route) => false);
                },
                child: const Text(
                  "Kembali ke Beranda",
                  style: TextStyle(
                    color: primaryBrown,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    decoration: TextDecoration.none, // Tanpa garis bawah
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget Helper untuk Kartu Pesanan
  Widget _buildOrderCard(Map<String, dynamic> order, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Order ID & Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(order['id'], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color)),
              const Text("Berhasil", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
            ],
          ),
          const Divider(height: 25),

          // Daftar Barang
          ...List.generate(order['items'].length, (i) {
            final item = order['items'][i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("• ${item['name']} x${item['qty']}", style: const TextStyle(color: Colors.black87)),
                  Text(formatRupiah(int.parse(item['price'].toString()) * (item['qty'] as int)), 
                      style: const TextStyle(fontSize: 13, color: Colors.grey)),
                ],
              ),
            );
          }),
          
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: DottedLine(),
          ),

          // Rincian Biaya
          _buildPriceRow("Subtotal", formatRupiah(order['subtotal'])),
          _buildPriceRow("Ongkos Kirim", formatRupiah(order['ongkir'])),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Total Pembayaran", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              Text(formatRupiah(order['total']), 
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: color)),
            ],
          ),
          
          const SizedBox(height: 15),
          Text("Waktu: ${order['tanggal'].toString().substring(0, 16)}", 
              style: const TextStyle(color: Colors.grey, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
          Text(value, style: const TextStyle(fontSize: 13, color: Colors.black54)),
        ],
      ),
    );
  }
}

// Widget Garis Putus-putus
class DottedLine extends StatelessWidget {
  const DottedLine({super.key});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(30, (index) => Expanded(
        child: Container(color: index % 2 == 0 ? Colors.transparent : Colors.grey.shade300, height: 1),
      )),
    );
  }
}