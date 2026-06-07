import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CustomOrderCard extends StatelessWidget {
  final int total;
  final VoidCallback onLongPress;
  const CustomOrderCard({Key? key, required this.total, required this.onLongPress}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String formatRp = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ').format(total);
    
    return GestureDetector(
      onLongPress: onLongPress, // Syarat 2: Gestur Long Press
      child: Card(
        child: ListTile(
          // Syarat Library 4: SVG Icon Placeholder (Abaikan error URL jika offline, ganti aset lokal jika ada)
          leading: Icon(Icons.shopping_bag, color: Colors.orange), 
          title: Text('Order Masuk'),
          subtitle: Text(formatRp, style: TextStyle(color: Colors.green)), // Syarat Library 3: Intl
          trailing: Text('Tekan Tahan\nUbah Status', style: TextStyle(fontSize: 10)),
        ),
      ),
    );
  }
}