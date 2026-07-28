import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Import halaman-halaman Anda
import 'pages/onboarding/onboarding_page.dart';
import 'pages/login/login_page.dart';
import 'pages/register/register_page.dart';
import 'pages/home/home_page.dart';
import 'pages/produk/produk_page.dart';
import 'pages/keranjang/keranjang_page.dart';
import 'pages/profil/profil_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Supabase
  await Supabase.initialize(
    url: 'https://xgnpamgerfbzvabrtyga.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhnbnBhbWdlcmZienZhYnJ0eWdhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQ4ODU4MDIsImV4cCI6MjEwMDQ2MTgwMn0.oK1wGF8-WmltjVk9nYytrFfoaNdHNQSvWd9R26mskZA',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AL Bakery',
      theme: ThemeData(
        // Menyesuaikan warna tema ke Cokelat Bakery agar serasi
        primaryColor: const Color(0xFF5D4037),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5D4037)),
        useMaterial3: true,
      ),
      initialRoute: '/onboarding',
      routes: {
        '/onboarding': (context) => const OnboardingPage(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/main': (context) => MainNavigation(), // Hapus const agar key terbaca
      },
    );
  }
}

// --- WIDGET PEMBUNGKUS NAVIGASI UTAMA ---
class MainNavigation extends StatefulWidget {
  // GlobalKey agar bisa diakses dari file mana saja
  static GlobalKey<_MainNavigationState> navKey =
      GlobalKey<_MainNavigationState>();

  MainNavigation() : super(key: navKey);

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  // Fungsi inilah yang dipanggil oleh tombol "Lihat Semua"
  void ubahTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  final List<Widget> _children = [
    HomePage(),
    ProdukPage(),
    KeranjangPage(), 
    ProfilPage(), 
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Menggunakan IndexedStack agar state halaman tidak hilang saat pindah tab
      body: IndexedStack(index: _currentIndex, children: _children),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF5D4037),
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bakery_dining_outlined),
            activeIcon: Icon(Icons.bakery_dining),
            label: 'Produk',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            activeIcon: Icon(Icons.shopping_cart),
            label: 'Keranjang',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
