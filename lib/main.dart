import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers/app_provider.dart';
import 'pages/dashboard_page.dart';
import 'pages/order_page.dart';
import 'pages/system_page.dart';
import 'pages/login_page.dart';
import 'pages/stock_order_page.dart'; // ← Halaman barumu

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AppProvider())],
      child: StockSyncApp(isLoggedIn: isLoggedIn),
    ),
  );
}

class StockSyncApp extends StatelessWidget {
  final bool isLoggedIn;
  const StockSyncApp({Key? key, required this.isLoggedIn}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'StockSync',
      theme: ThemeData(
        primaryColor: const Color(0xFF03A9F4),
        scaffoldBackgroundColor: const Color(0xFFF0F8FF),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF03A9F4)),
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF03A9F4),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.symmetric(vertical: 8),
        ),
      ),
      home: isLoggedIn ? MainScreen() : LoginPage(),
    );
  }
}

class MainScreen extends StatelessWidget {
  MainScreen({Key? key}) : super(key: key);

  final List<Widget> _screens = [
    Member1Screen(),         // Tab 1 – Dashboard (Anggota 1)
    Member2Screen(),         // Tab 2 – Transaksi (Anggota 2)
    const StockOrderPage(),  // Tab 3 – Stok & Pesanan (Kamu) ← BARU
    SystemPage(),            // Tab 4 – Sistem (Anggota 4)
  ];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'StockSync Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('isLoggedIn', false);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => LoginPage()),
              );
            },
          ),
        ],
      ),
      body: _screens[provider.tabIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.white,
          currentIndex: provider.tabIndex,
          onTap: (index) => provider.setTab(index),
          selectedItemColor: const Color(0xFF03A9F4),
          unselectedItemColor: Colors.grey.shade400,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          type: BottomNavigationBarType.fixed, // wajib jika tab > 3
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_rounded),
              label: 'Transaksi',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.store_rounded), // Tab barumu
              label: 'Stok & Order',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.cloud_sync_rounded),
              label: 'Sistem',
            ),
          ],
        ),
      ),
    );
  }
}