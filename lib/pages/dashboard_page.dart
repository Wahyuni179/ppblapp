import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../helpers/log_helper.dart';
import '../helpers/app_provider.dart';
import '../widgets/crud_forms.dart';
import 'category_page.dart'; // Import pintu masuk halaman kategori

class Member1Screen extends StatelessWidget {
  const Member1Screen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Menghubungkan ke AppProvider untuk mengambil data produk dan fungsi delete secara real-time
    final provider = Provider.of<AppProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA), // Warna latar belakang abu-biru muda yang soft
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ─── TOMBOL PINTU MASUK KE HALAMAN KATEGORI ───
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white, 
              foregroundColor: const Color(0xFF03A9F4),
              padding: const EdgeInsets.symmetric(vertical: 14),
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.category_rounded, size: 22),
            label: const Text(
              'Kelola Kategori Produk', 
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            onPressed: () {
              // Navigasi menuju Halaman Kategori Produk
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => CategoryPage()),
              );
            },
          ),
          const SizedBox(height: 24),

          // ─── SEKSI STATISTIK PENJUALAN (PIE CHART) ───
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Statistik Penjualan', 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              Chip(
                label: const Text('Bulan Ini', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)), 
                backgroundColor: Colors.blue.shade50,
                side: BorderSide.none,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 150,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 4, 
                    centerSpaceRadius: 40,
                    sections: [
                      PieChartSectionData(
                        value: 40, 
                        color: const Color(0xFF03A9F4), 
                        title: 'Tokopedia\n40%', 
                        radius: 35, 
                        titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                      PieChartSectionData(
                        value: 60, 
                        color: const Color(0xFF81D4FA), 
                        title: 'Shopee\n60%', 
                        radius: 35, 
                        titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ─── SEKSI TREN PENDAPATAN (CUSTOM PAINT WAVE) ───
          const Text(
            'Tren Pendapatan', 
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 10),
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              height: 180, 
              width: double.infinity, 
              padding: const EdgeInsets.only(top: 20),
              child: CustomPaint(painter: SmoothWavePainter()), 
            ),
          ),
          const SizedBox(height: 24),

          // ─── SEKSI DAFTAR STOK PRODUK (CRUD LISTVIEW) ───
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Stok Produk', 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              TextButton.icon(
                onPressed: () => CrudForms.showAddProductForm(context), 
                icon: const Icon(Icons.add, color: Color(0xFF03A9F4)), 
                label: const Text('Tambah', style: TextStyle(color: Color(0xFF03A9F4), fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          
          // Kondisi jika data kosong atau membaca data dari Provider
          provider.productList.isEmpty 
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30), 
                    child: Text(
                      "Belum ada produk.\nKlik + Tambah untuk mengisi inventaris.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, height: 1.4),
                    ),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true, 
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: provider.productList.length,
                  itemBuilder: (context, index) {
                    final prod = provider.productList[index];
                    return CustomProductCard(
                      name: prod['name'] ?? 'Tanpa Nama', 
                      stock: prod['stock'] ?? 0, 
                      onSwipe: () => provider.deleteProduct(prod['id']),
                    );
                  },
                ),
        ],
      ),
    );
  }
}

// ─── WIDGET CUSTOM PAINTER UNTUK GRAFIK GELOMBANG ───
class SmoothWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    var paint = Paint()
      ..color = const Color(0xFF03A9F4)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
      
    var path = Path();
    path.moveTo(0, size.height * 0.8);
    path.quadraticBezierTo(size.width * 0.25, size.height * 0.4, size.width * 0.5, size.height * 0.6);
    path.quadraticBezierTo(size.width * 0.75, size.height * 0.8, size.width, size.height * 0.2);
    canvas.drawPath(path, paint);

    // Memberikan warna gradasi transparan di bawah garis gelombang
    var fillPaint = Paint()
      ..color = const Color(0xFF03A9F4).withOpacity(0.1)
      ..style = PaintingStyle.fill;
      
    var fillPath = Path.from(path);
    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();
    canvas.drawPath(fillPath, fillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── WIDGET CARD PRODUK DENGAN FITUR SWIPE TO DELETE ───
class CustomProductCard extends StatelessWidget {
  final String name;
  final int stock;
  final VoidCallback onSwipe;

  const CustomProductCard({
    Key? key, 
    required this.name, 
    required this.stock, 
    required this.onSwipe,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: UniqueKey(),
      direction: DismissDirection.endToStart, // Geser dari kanan ke kiri untuk menghapus
      onDismissed: (_) => onSwipe(),
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(color: Colors.red.shade300, borderRadius: BorderRadius.circular(16)),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 30),
      ),
      child: Card(
        elevation: 2,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.inventory_2_rounded, color: Color(0xFF03A9F4)),
          ),
          title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          subtitle: Text('Sisa stok di gudang', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: stock <= 5 ? Colors.red.shade400 : const Color(0xFF03A9F4), // Berubah merah jika stok menipis (<=5)
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$stock unit', 
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ),
      ),
    );
  }
}