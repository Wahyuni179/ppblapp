import 'package:flutter/material.dart';


class SalesChartWidget extends StatelessWidget {
  const SalesChartWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180, // Ditinggikan sedikit agar gelombang terlihat jelas
      width: double.infinity,
      padding: const EdgeInsets.only(top: 20),
      child: CustomPaint(painter: SmoothWavePainter()),
    );
  }
}

class SmoothWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Pengaturan kuas untuk garis utama
    var paint = Paint()
      ..color = const Color(0xFF03A9F4)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Membuat jalur garis melengkung menggunakan Algoritma Bezier
    var path = Path();
    path.moveTo(0, size.height * 0.8);
    path.quadraticBezierTo(size.width * 0.25, size.height * 0.4, size.width * 0.5, size.height * 0.6);
    path.quadraticBezierTo(size.width * 0.75, size.height * 0.8, size.width, size.height * 0.2);
    canvas.drawPath(path, paint);

    // Pengaturan kuas untuk efek gradasi/fill transparan di bawah garis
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

// ============================================================================
// 2. Custom Widget (Syarat 2: Gestur Swipe / Dismissible) - Diupdate dengan UI Modern
// ============================================================================
class CustomProductCard extends StatelessWidget {
  final String name;
  final int stock; // Tambahan parameter wajib untuk logika warna peringatan stok
  final VoidCallback onSwipe;
  
  const CustomProductCard({
    Key? key, 
    required this.name, 
    required this.stock, 
    required this.onSwipe
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: UniqueKey(),
      direction: DismissDirection.endToStart, // Membatasi swipe hanya dari Kanan ke Kiri
      onDismissed: (_) => onSwipe(),
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.red.shade400, 
          borderRadius: BorderRadius.circular(16)
        ),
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
            decoration: BoxDecoration(
              color: Colors.blue.shade50, 
              borderRadius: BorderRadius.circular(12)
            ),
            child: const Icon(Icons.inventory_2_rounded, color: Color(0xFF03A9F4)),
          ),
          title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          subtitle: Text('Sisa stok di gudang', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              // Logika Cerdas: Berubah merah jika stok aksesoris menyentuh 5 ke bawah
              color: stock <= 5 ? Colors.red.shade400 : const Color(0xFF03A9F4),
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