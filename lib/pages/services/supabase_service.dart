import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';

class SupabaseService {
  // Instance client Supabase
  final _client = Supabase.instance.client;

  // --- LOGIKA AUTHENTICATION ---

  // 1. LOGIN GOOGLE (Android/Web)
  Future<void> signInWithGoogle() async {
    try {
      // Menggunakan Web Client ID sebagai serverClientId agar dikenali oleh Supabase
      const webClientId =
          '736900760074-4u4ehmi3mv2do4gitni4qg8dl41avlkq.apps.googleusercontent.com';

      final GoogleSignIn googleSignIn = GoogleSignIn(
        serverClientId: webClientId,
      );

      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) return; // User membatalkan login

      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;
      final idToken = googleAuth.idToken;

      if (idToken == null) throw 'ID Token tidak ditemukan.';

      await _client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );
    } catch (e) {
      throw 'Gagal Login Google: $e';
    }
  }

  // 2. LOGOUT
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  // 3. CEK USER AKTIF
  User? get currentUser => _client.auth.currentUser;

  // --- LOGIKA DATABASE (CRUD) ---

  // 4. AMBIL SEMUA PRODUK
  Future<List<Map<String, dynamic>>> getProducts() async {
    // Kita mengambil semua kolom produk (*)
    // DAN mengambil kolom 'name' dari tabel relasi 'categories'
    final response = await Supabase.instance.client
        .from('products')
        .select('*, categories(name)');

    return List<Map<String, dynamic>>.from(response);
  }

  // 5. UPDATE STOK (Untuk Admin)
  Future<void> updateStock(int productId, int newStock) async {
    try {
      await _client
          .from('products')
          .update({'stock': newStock})
          .eq('id', productId);
    } catch (e) {
      throw 'Gagal update stok: $e';
    }
  }

  // 6. AMBIL LAPORAN PENJUALAN
  Future<List<Map<String, dynamic>>> getDailyReport() async {
    try {
      final data = await _client.from('daily_report').select();
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      throw 'Gagal mengambil laporan: $e';
    }
  }
}
