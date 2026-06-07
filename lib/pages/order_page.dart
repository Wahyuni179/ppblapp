import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../helpers/log_helper.dart';
import '../helpers/app_provider.dart';
import '../widgets/crud_forms.dart';
import 'customer_page.dart'; // Wajib ada import ini!
import 'target_page.dart';   // Wajib ada import ini untuk halaman target!

class Member2Screen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // KOLOM TOMBOL PINTU MASUK (PELANGGAN & TARGET)
          Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white, 
                    foregroundColor: const Color(0xFF03A9F4),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                  ),
                  icon: const Icon(Icons.contact_phone_rounded),
                  label: const Text('Buku Kontak Pelanggan', style: TextStyle(fontWeight: FontWeight.bold)),
                  onPressed: () {
                    // Logika untuk berpindah ke halaman Pelanggan
                    Navigator.push(context, MaterialPageRoute(builder: (context) => CustomerPage()));
                  },
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white, 
                    foregroundColor: const Color(0xFF03A9F4),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                  ),
                  icon: const Icon(Icons.track_changes_rounded),
                  label: const Text('Target & Performa', style: TextStyle(fontWeight: FontWeight.bold)),
                  onPressed: () {
                    // Logika untuk berpindah ke halaman Target
                    Navigator.push(context, MaterialPageRoute(builder: (context) => TargetPage()));
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // --- Kodingan Lama (Daftar Pesanan) ---
          const Text('Pesanan Terbaru', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          provider.orderList.isEmpty 
          ? const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("Belum ada pesanan.")))
          : ListView.builder(
              shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              itemCount: provider.orderList.length,
              itemBuilder: (context, index) {
                final order = provider.orderList[index];
                return CustomOrderCard(
                  orderId: 'ORD-00${order['id']}', customer: order['customer'], 
                  total: order['total'], status: order['status'], 
                  onLongPress: () { /* Fungsi update status */ }
                );
              },
            ),
          const SizedBox(height: 20),
          const Text('Pemberitahuan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Card(
            child: ListTile(
              leading: Icon(Icons.warning_amber_rounded, color: Colors.orange.shade400, size: 32),
              title: const Text('Sistem Siap', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Database SQLite sudah aktif dan terhubung.'),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => CrudForms.showAddOrderForm(context),
        backgroundColor: const Color(0xFF03A9F4),
        icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
        label: const Text('Pesanan Manual', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

// ================= WIDGET ANGGOTA 2 =================
class CustomOrderCard extends StatelessWidget {
  final String orderId;
  final String customer;
  final int total;
  final String status;
  final VoidCallback onLongPress;

  const CustomOrderCard({Key? key, required this.orderId, required this.customer, required this.total, required this.status, required this.onLongPress}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String formatRp = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(total);
    Color statusColor = status == 'Selesai' ? Colors.green : (status == 'Dikirim' ? Colors.blue : Colors.orange);

    return GestureDetector(
      onLongPress: onLongPress,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(orderId, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                    child: Text(status, style: TextStyle(color: statusColor, fontWeight: FontWeight.w600, fontSize: 12)),
                  )
                ],
              ),
              const Divider(height: 20, thickness: 1),
              Row(
                children: [
                  CircleAvatar(backgroundColor: Colors.blue.shade50, child: const Icon(Icons.person, color: Color(0xFF03A9F4))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(customer, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const Text('Pesanan Manual', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                  Text(formatRp, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF03A9F4))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}