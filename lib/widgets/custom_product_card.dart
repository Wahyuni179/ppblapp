import 'package:flutter/material.dart';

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
      direction: DismissDirection.endToStart,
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