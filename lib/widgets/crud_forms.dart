import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../helpers/app_provider.dart';

class CrudForms {
  
  // =========================================================
  // 1. FORM TAMBAH PRODUK (Anggota 1)
  // =========================================================
  static void showAddProductForm(BuildContext context) {
    final nameController = TextEditingController();
    final stockController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Tambah Produk Baru', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nama Produk', border: OutlineInputBorder(), prefixIcon: Icon(Icons.inventory_2)),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: stockController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Jumlah Stok', border: OutlineInputBorder(), prefixIcon: Icon(Icons.numbers)),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF03A9F4), foregroundColor: Colors.white),
                  onPressed: () {
                    if (nameController.text.isNotEmpty && stockController.text.isNotEmpty) {
                      Provider.of<AppProvider>(context, listen: false).addProduct(
                        nameController.text, 
                        int.parse(stockController.text)
                      );
                      Navigator.pop(context); // Tutup form setelah simpan
                    }
                  },
                  child: const Text('Simpan Produk', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  // =========================================================
  // 2. FORM TAMBAH PESANAN (Anggota 2)
  // =========================================================
  static void showAddOrderForm(BuildContext context) {
    final customerController = TextEditingController();
    final totalController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Buat Pesanan Manual', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              TextField(
                controller: customerController,
                decoration: const InputDecoration(labelText: 'Nama Pelanggan', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: totalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Total Harga (Rp)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.monetization_on)),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF03A9F4), foregroundColor: Colors.white),
                  onPressed: () {
                    if (customerController.text.isNotEmpty && totalController.text.isNotEmpty) {
                      Provider.of<AppProvider>(context, listen: false).addOrder(
                        customerController.text, 
                        int.parse(totalController.text)
                      );
                      Navigator.pop(context); // Tutup form setelah simpan
                    }
                  },
                  child: const Text('Simpan Pesanan', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  // =========================================================
  // 3. FORM TAMBAH/EDIT AKUN KASIR (Bagian Kamu - Anggota 3)
  // =========================================================
  static void showKasirForm(BuildContext context, {String? initialName, required Function(String) onSave}) {
    // Jika sedang edit, namanya otomatis terisi. Jika baru, kosong.
    final nameController = TextEditingController(text: initialName ?? '');

    // Menggunakan Bottom Sheet 
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Judul berubah otomatis tergantung tambah atau edit
              Text(
                initialName == null ? 'Tambah Akun Kasir' : 'Edit Akun Kasir', 
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
              ),
              const SizedBox(height: 15),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Akun', 
                  border: OutlineInputBorder(), 
                  prefixIcon: Icon(Icons.admin_panel_settings)
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF03A9F4), foregroundColor: Colors.white),
                  onPressed: () {
                    if (nameController.text.isNotEmpty) {
                      onSave(nameController.text); // Mengirim nama ke halaman Sistem kamu
                      Navigator.pop(context); // Menutup form meluncur
                    }
                  },
                  child: const Text('Simpan Akun', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}