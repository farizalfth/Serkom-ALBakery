import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:serkom/pages/keranjang/notifikasi_page.dart';
import 'package:serkom/pages/services/pesanan_service.dart';
import '../services/cart_service.dart';

class CheckoutPage extends StatefulWidget {
  final int subtotal;
  final int ongkir;
  const CheckoutPage({super.key, required this.subtotal, required this.ongkir});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _hpController = TextEditingController();
  final TextEditingController _alamatController = TextEditingController();

  String _latitude = "Belum diambil";
  String _longitude = "Belum diambil";
  bool _isGettingLocation = false;

  // --- FUNGSI AMBIL KOORDINAT SAJA ---
  Future<void> _getCurrentLocation() async {
    setState(() => _isGettingLocation = true);

    try {
      // 1. Cek & Ambil Izin GPS
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw 'Layanan lokasi (GPS) nonaktif.';

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied)
          throw 'Izin lokasi ditolak.';
      }

      // 2. Ambil Posisi
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _latitude = position.latitude.toString();
        _longitude = position.longitude.toString();
        _isGettingLocation = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Koordinat GPS berhasil dikunci!")),
      );
    } catch (e) {
      setState(() => _isGettingLocation = false);
      _showErrorDialog("Gagal mengambil GPS: $e");
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Peringatan"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hpController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryBrown = Color(0xFF5D4037);
    const Color bgColor = Color(0xFFFDF9F3);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text(
          "Form Pemesanan",
          style: TextStyle(fontWeight: FontWeight.bold, color: primaryBrown),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        // --- MENGHILANGKAN TOMBOL BACK ---
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel("Nama Lengkap"),
            _buildTextField(
              _namaController,
              "Masukkan nama Anda",
              Icons.person_outline,
            ),

            const SizedBox(height: 15),
            _buildLabel("Nomor HP"),
            _buildTextField(
              _hpController,
              "Contoh: 08123456789",
              Icons.phone_android_outlined,
              isNumber: true,
            ),

            const SizedBox(height: 15),
            _buildLabel("Alamat Lengkap"),
            _buildTextField(
              _alamatController,
              "Masukkan alamat pengiriman manual...",
              Icons.map_outlined,
              maxLines: 3,
            ),

            const SizedBox(height: 25),
            _buildLabel("Titik Lokasi Rumah"),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.red),
                      const SizedBox(width: 15),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Lat : $_latitude",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            "Long: $_longitude",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryBrown,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isGettingLocation
                          ? null
                          : _getCurrentLocation,
                      icon: _isGettingLocation
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.gps_fixed,
                              color: Colors.white,
                              size: 20,
                            ),
                      label: Text(
                        _isGettingLocation
                            ? "Mencari GPS..."
                            : "Ambil Lokasi GPS Sekarang",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBrown,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: () {
                  if (_namaController.text.isEmpty ||
                      _alamatController.text.isEmpty ||
                      _latitude == "Belum diambil") {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Mohon isi Nama, Alamat, dan Ambil GPS!"),
                      ),
                    );
                    return;
                  }
                  _showSuccessDialog();
                },
                child: const Text(
                  "Pesan Sekarang",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hint,
    IconData icon, {
    bool isNumber = false,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10),
        ],
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.grey),
          hintText: hint,
          contentPadding: const EdgeInsets.all(18),
          border: InputBorder.none,
        ),
      ),
    );
  }

  void _showSuccessDialog() {
    final now = DateTime.now();

    // 1. Generate nomor pesanan sesuai jam: AL + JamMenitDetik
    // Contoh: Jam 21:13:17 menjadi AL211317
    String orderId =
        "AL${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}";

    // 2. Simpan ke riwayat pesanan (Pastikan menggunakan named parameters sesuai perbaikan sebelumnya)
    PesananService().tambahPesanan(
      orderId: orderId,
      items: CartService().items,
      subtotal: widget.subtotal,
      ongkir: widget.ongkir,
      namaPembeli: _namaController.text,
    );

    // 3. KOSONGKAN KERANJANG OTOMATIS
    CartService().clearCart();

    // 4. Tampilkan Halaman Berhasil (Gambar 2)
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return Scaffold(
          backgroundColor: const Color(0xFFFDF9F3), // Warna Krem Background
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Ikon Centang Hijau
                  const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 120,
                  ),
                  const SizedBox(height: 30),

                  // Judul
                  const Text(
                    "Pesanan Berhasil!",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E20),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // Teks Deskripsi
                  const Text(
                    "Terima kasih, pesanan Anda telah kami terima.\nKami akan segera memproses pesanan Anda.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 35),

                  // KARTU NOMOR PESANAN (Kotak Putih)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: const Color(0xFFF5E0D6)),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "Nomor Pesanan",
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          orderId,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 45),

                  // BUTTON: LIHAT PESANAN SAYA (Warna Cokelat)
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5D4037),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () {
                        // Pindah ke halaman Notifikasi dan hapus semua tumpukan halaman
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const NotifikasiPage(),
                          ),
                          (route) => false,
                        );
                      },
                      child: const Text(
                        "Lihat Pesanan Saya",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),

                  // BUTTON: KEMBALI KE BERANDA (Tanpa Garis Bawah)
                  GestureDetector(
                    onTap: () {
                      // Kembali ke Home (MainNavigation)
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/main',
                        (route) => false,
                      );
                    },
                    child: const Text(
                      "Kembali ke Keranjang Belanja",
                      style: TextStyle(
                        color: Color(0xFF5D4037),
                        fontWeight: FontWeight.bold,
                        decoration:
                            TextDecoration.none, // Garis bawah dihilangkan
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
