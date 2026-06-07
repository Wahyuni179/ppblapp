import 'package:flutter/material.dart';

class MarketplaceCard extends StatelessWidget {
  final String name;
  final String initial;
  final Color color;
  final String lastSync;
  // 1. Variabel kita kembalikan menjadi onDoubleTap
  final VoidCallback onDoubleTap; 

  const MarketplaceCard({
    Key? key,
    required this.name,
    required this.initial,
    required this.color,
    required this.lastSync,
    required this.onDoubleTap, // 2. Jangan lupa disesuaikan di sini
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 3. Bungkus Card dengan GestureDetector agar bisa mendeteksi ketukan
    return GestureDetector(
      onDoubleTap: onDoubleTap, 
      child: Card(
        elevation: 2, 
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
          child: Column(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: color.withOpacity(0.15),
                child: Text(initial, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
              ),
              const SizedBox(height: 12),
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              
              // 4. Tombol Sinkron dihapus, diganti dengan Label Status yang elegan
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(20)),
                child: const Text('Tersambung', style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.w600)),
              ),
              
              const SizedBox(height: 15),
              
              // 5. Menambahkan petunjuk samar agar pengguna tahu cara pakainya
              const Text('Ketuk Ganda', style: TextStyle(fontSize: 11, color: Colors.grey)),
              const Text('Untuk Sync', style: TextStyle(fontSize: 11, color: Colors.grey)),
              const SizedBox(height: 10),
              
              // Teks waktu terakhir tersinkronisasi
              Text(lastSync, style: const TextStyle(fontSize: 10, color: Color(0xFF03A9F4), fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}