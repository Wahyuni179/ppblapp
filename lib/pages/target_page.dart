import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

class TargetPage extends StatefulWidget {
  @override
  _TargetPageState createState() => _TargetPageState();
}

class _TargetPageState extends State<TargetPage> {
  // SYARAT: 2 Key Shared Preference untuk 1 Orang
  int _targetPenjualan = 50; // Key 1: target_penjualan 
  bool _showPercentage = false; // Key 2: show_percentage 

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  // Fungsi Membaca Shared Preferences
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _targetPenjualan = prefs.getInt('target_penjualan') ?? 50;
      _showPercentage = prefs.getBool('show_percentage') ?? false;
    });
  }

  // Fungsi Menyimpan Key 1 (Target)
  Future<void> _saveTarget(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('target_penjualan', value);
  }

  // Fungsi Menyimpan Key 2 (Tampilan Persentase)
  Future<void> _togglePercentage(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('show_percentage', value);
    setState(() {
      _showPercentage = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Target & Performa', style: TextStyle(fontWeight: FontWeight.bold))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Atur Target Harian', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text(
            '💡 Geser (Swipe) layar ke kiri atau kanan pada area lingkaran di bawah ini untuk mengatur target pesanan harianmu.', 
            style: TextStyle(fontSize: 13, color: Colors.grey)
          ),
          const SizedBox(height: 20),
          
          // SYARAT: Gestur Tambahan (Selain onTap) yaitu onPanUpdate (Drag/Swipe)
          GestureDetector(
            onPanUpdate: (details) {
              setState(() {
                // Jika di-swipe ke kanan bertambah, ke kiri berkurang
                _targetPenjualan += (details.delta.dx > 0 ? 1 : -1);
                if (_targetPenjualan < 10) _targetPenjualan = 10;
                if (_targetPenjualan > 200) _targetPenjualan = 200;
              });
            },
            onPanEnd: (details) {
              _saveTarget(_targetPenjualan); // Simpan ke SharedPrefs saat jari dilepas
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Target berhasil disimpan!'), duration: Duration(seconds: 1))
              );
            },
            child: Container(
              height: 280,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // SYARAT: Custom Widget dengan Custom Drawing (Murni buatan sendiri)
                  SizedBox(
                    width: 220, height: 220,
                    child: CustomPaint(
                      painter: TargetRingPainter(progress: _targetPenjualan / 200),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _showPercentage ? '${(_targetPenjualan / 200 * 100).toInt()}%' : '$_targetPenjualan', 
                        style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Color(0xFF03A9F4))
                      ),
                      Text(_showPercentage ? 'Dari Kapasitas' : 'Pesanan', style: const TextStyle(fontSize: 16, color: Colors.grey)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 30),
          const Text('Pengaturan (Shared Prefs)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Card(
            child: SwitchListTile(
              title: const Text('Tampilkan dalam Persen (%)', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Ubah angka target di tengah lingkaran menjadi persentase.'),
              activeColor: const Color(0xFF03A9F4),
              value: _showPercentage,
              onChanged: _togglePercentage, // Menyimpan Key ke-2
            ),
          ),
        ],
      ),
    );
  }
}

// ================= CUSTOM WIDGET & DRAWING ANGGOTA 2 =================
class TargetRingPainter extends CustomPainter {
  final double progress; 

  TargetRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    Paint backgroundPaint = Paint()
      ..color = Colors.blue.shade50
      ..strokeWidth = 20
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    Paint progressPaint = Paint()
      ..color = const Color(0xFF03A9F4)
      ..strokeWidth = 20
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    Offset center = Offset(size.width / 2, size.height / 2);
    double radius = min(size.width / 2, size.height / 2) - 10;

    canvas.drawCircle(center, radius, backgroundPaint);

    double sweepAngle = 2 * pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2, 
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant TargetRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}