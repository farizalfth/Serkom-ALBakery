import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;

  String _fullName = "";
  String _email = "";
  String _phone = "";
  String? _avatarUrl;
  String _manualAddress = "Alamat belum diatur";

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  // --- 1. READ: Ambil Data User ---
  Future<void> _fetchUserData() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user != null) {
        final data = await _supabase
            .from('profiles')
            .select()
            .eq('id', user.id)
            .single();
        setState(() {
          _fullName = data['full_name'] ?? 'User';
          _email = data['email'] ?? '';
          _phone = data['phone'] ?? '';
          _avatarUrl = data['avatar_url'];
          _manualAddress = data['manual_address'] ?? "Alamat belum diatur";
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- 2. UPDATE: Upload Foto Profil (Fix Web & Mobile) ---
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );

    if (image != null) {
      setState(() => _isLoading = true);
      try {
        final userId = _supabase.auth.currentUser!.id;

        // PERBAIKAN 1: Gunakan timestamp agar nama file selalu unik
        // Contoh hasil: avatar_1722100000.png
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final fileName = 'avatar_$userId\_$timestamp.png';

        final imageBytes = await image.readAsBytes();

        // Upload ke bucket 'avatars'
        await _supabase.storage
            .from('avatars')
            .uploadBinary(
              fileName,
              imageBytes,
              fileOptions: const FileOptions(
                contentType: 'image/png',
                upsert: true,
              ),
            );

        // Ambil Public URL baru
        final String publicUrl = _supabase.storage
            .from('avatars')
            .getPublicUrl(fileName);

        // PERBAIKAN 2: Update link baru ke tabel profiles
        await _supabase
            .from('profiles')
            .update({'avatar_url': publicUrl})
            .eq('id', userId);

        // Refresh data
        await _fetchUserData();
        _showSnackBar("Foto profil diperbarui!", Colors.green);
      } catch (e) {
        _showSnackBar("Gagal ganti foto: $e", Colors.red);
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  // --- 3. CRUD: Update Alamat Manual ---
  void _showAddressDialog() {
    // Ambil alamat saat ini, jika default kosongkan textfield
    final addressCtrl = TextEditingController(
      text: _manualAddress == "Alamat belum diatur" ? "" : _manualAddress,
    );

    showDialog(
      context: context,
      barrierDismissible: false, // User harus klik Batal atau Simpan
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Atur Alamat Pengiriman"),
        content: TextField(
          controller: addressCtrl,
          maxLines: 3,
          autofocus: true,
          decoration: InputDecoration(
            hintText: "Contoh: Jl. Malioboro No. 1, Yogyakarta",
            filled: true,
            fillColor: Colors.brown.withOpacity(0.05),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          // TOMBOL BATAL (PASTI BERFUNGSI)
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Menutup dialog
            },
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),

          // TOMBOL SIMPAN
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5D4037),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              try {
                final userId = _supabase.auth.currentUser?.id;
                if (userId == null) return;

                // Proses simpan ke Supabase
                await _supabase
                    .from('profiles')
                    .update({'manual_address': addressCtrl.text.trim()})
                    .eq('id', userId);

                if (mounted) {
                  await _fetchUserData(); // Ambil data terbaru
                  Navigator.of(context).pop(); // Tutup dialog
                  _showSnackBar("Alamat berhasil disimpan", Colors.green);
                }
              } catch (e) {
                // Jika error, tampilkan pesan errornya
                _showSnackBar(
                  "Gagal simpan: Periksa RLS/Kolom Tabel",
                  Colors.red,
                );
                debugPrint("Error Update Alamat: $e");
              }
            },
            child: const Text("Simpan", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryBrown = Color(0xFF5D4037);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF9F3),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryBrown))
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(25.0),
                child: Column(
                  children: [
                    const Text(
                      "Profil Saya",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // HEADER: FOTO PROFIL
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 4),
                            boxShadow: [
                              BoxShadow(color: Colors.black12, blurRadius: 10),
                            ],
                          ),
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            backgroundImage: _avatarUrl != null
                                ? NetworkImage(_avatarUrl!)
                                : const AssetImage('assets/images/Hero.png')
                                      as ImageProvider,
                          ),
                        ),
                        GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: const BoxDecoration(
                              color: primaryBrown,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Text(
                      _fullName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: primaryBrown,
                      ),
                    ),
                    Text(_email, style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 40),

                    // MENU TILES
                    _buildMenuTile(
                      Icons.person,
                      "Data Diri",
                      "Ubah nama dan nomor HP",
                      () => _showEditDialog(),
                    ),
                    _buildMenuTile(
                      Icons.location_on,
                      "Alamat Saya",
                      _manualAddress,
                      () => _showAddressDialog(),
                    ),
                    _buildMenuTile(
                      Icons.info_outline,
                      "Tentang AL Bakery",
                      "Informasi Toko & Bantuan",
                      () => _showShopInfo(),
                    ),

                    const SizedBox(height: 40),

                    // TOMBOL KELUAR
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: _showLogoutDialog,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                        child: const Text(
                          "Keluar Akun",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildMenuTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFF5D4037)),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right, size: 20),
      ),
    );
  }

  void _showEditDialog() {
    final nameCtrl = TextEditingController(text: _fullName);
    final phoneCtrl = TextEditingController(text: _phone);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Data Diri"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: "Nama"),
            ),
            TextField(
              controller: phoneCtrl,
              decoration: const InputDecoration(labelText: "Nomor HP"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () async {
              await _supabase
                  .from('profiles')
                  .update({'full_name': nameCtrl.text, 'phone': phoneCtrl.text})
                  .eq('id', _supabase.auth.currentUser!.id);
              _fetchUserData();
              Navigator.pop(context);
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  void _showShopInfo() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(30),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "AL Bakery v1.0",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 15),
            Text(
              "Kami melayani pesanan roti segar setiap hari. Hubungi kami di cs@albakery.com untuk bantuan lebih lanjut.",
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Keluar"),
        content: const Text("Yakin ingin keluar dari AL Bakery?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () async {
              await _supabase.auth.signOut();
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
            child: const Text("Keluar"),
          ),
        ],
      ),
    );
  }
}
