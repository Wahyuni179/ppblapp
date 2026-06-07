import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Member3Screen extends StatefulWidget {
  @override
  _Member3ScreenState createState() => _Member3ScreenState();
}

class _Member3ScreenState extends State<Member3Screen> {
  // Variabel untuk fitur Shared Preferences interaktif
  bool autoSync = false;
  bool notifSistem = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  // Fungsi READ SharedPreferences
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      autoSync = prefs.getBool('autoSync') ?? false;
      notifSistem = prefs.getBool('notifSistem') ?? true;
    });
  }

  // Fungsi UPDATE SharedPreferences
  Future<void> _togglePreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
    setState(() {
      if (key == 'autoSync') autoSync = value;
      if (key == 'notifSistem') notifSistem = value;
    });
  }

  void _triggerDioSync(BuildContext context, String store) async {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Menyinkronkan $store...'), duration: const Duration(seconds: 1)));
    try {
      await Dio().get('https://jsonplaceholder.typicode.com/posts/1'); // Simulasi API
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('✅ $store Berhasil Disinkronkan!'), backgroundColor: Colors.green));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('❌ Gagal Sinkronisasi'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Koneksi Marketplace', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: MarketplaceCard(store: 'Tokopedia', logoUrl: 'T', onDoubleTap: () => _triggerDioSync(context, 'Tokopedia'))),
            const SizedBox(width: 10),
            Expanded(child: MarketplaceCard(store: 'Shopee', logoUrl: 'S', onDoubleTap: () => _triggerDioSync(context, 'Shopee'))),
          ],
        ),
        const SizedBox(height: 30),
        const Text('Pengaturan Sistem Lokal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const Text('Data disimpan menggunakan Shared Preferences', style: TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 10),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                activeColor: const Color(0xFF03A9F4),
                title: const Text('Sinkronisasi Otomatis', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Update stok otomatis ke semua channel'),
                value: autoSync,
                onChanged: (val) => _togglePreference('autoSync', val),
              ),
              const Divider(height: 0),
              SwitchListTile(
                activeColor: const Color(0xFF03A9F4),
                title: const Text('Notifikasi Suara', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Bunyikan peringatan saat ada order masuk'),
                value: notifSistem,
                onChanged: (val) => _togglePreference('notifSistem', val),
              ),
            ],
          ),
        )
      ],
    );
  }
}

// ================= WIDGET ANGGOTA 3 =================
// Custom Widget + Double Tap 
class MarketplaceCard extends StatelessWidget {
  final String store;
  final String logoUrl;
  final VoidCallback onDoubleTap;

  const MarketplaceCard({Key? key, required this.store, required this.logoUrl, required this.onDoubleTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: onDoubleTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: store == 'Tokopedia' ? Colors.green.shade100 : Colors.orange.shade100,
                child: Text(logoUrl, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: store == 'Tokopedia' ? Colors.green : Colors.deepOrange)),
              ),
              const SizedBox(height: 10),
              Text(store, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(10)),
                child: const Text('Tersambung', style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 10),
              const Text('Ketuk Ganda\nUntuk Sync', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}