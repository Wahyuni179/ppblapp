import 'package:flutter/material.dart';

class MarketplaceCard extends StatelessWidget {
  final String store;
  final VoidCallback onDoubleTap;
  const MarketplaceCard({Key? key, required this.store, required this.onDoubleTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: onDoubleTap, // Syarat 2: Gestur Double Tap
      child: Card(
        child: ListTile(
          leading: Icon(Icons.store),
          title: Text(store),
          trailing: Text('Ketuk Ganda\nUntuk Sync', style: TextStyle(fontSize: 10)),
        ),
      ),
    );
  }
}