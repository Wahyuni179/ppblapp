import 'package:flutter/material.dart';
import '../helpers/db_helper_supplier.dart'; 
import '../helpers/log_helper.dart'; 

class SupplierPage extends StatefulWidget {
  const SupplierPage({Key? key}) : super(key: key);

  @override
  _SupplierPageState createState() => _SupplierPageState();
}

class _SupplierPageState extends State<SupplierPage> {
  List<Map<String, dynamic>> listSupplier = [];

  @override
  void initState() {
    super.initState();
    _refreshData(); 
  }

  Future<void> _refreshData() async {
    final data = await DbHelperSupplier.getSuppliers();
    setState(() {
      listSupplier = data;
    });
  }

  Future<void> _deleteSupplier(int id, String nama) async {
    await DbHelperSupplier.deleteSupplier(id);
    await LogHelper.addLog("Menghapus data pabrik/supplier: $nama");
    _refreshData(); 
    
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data supplier dihapus!'), backgroundColor: Colors.red),
    );
  }

  void _showFormDialog({Map<String, dynamic>? existingData}) {
    final isEdit = existingData != null;
    final nameController = TextEditingController(text: isEdit ? existingData['nama'] : '');
    final contactController = TextEditingController(text: isEdit ? existingData['kontak'] : '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Text(isEdit ? 'Edit Supplier' : 'Tambah Pabrik/Supplier Baru', style: const TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nama Konveksi/Supplier', prefixIcon: Icon(Icons.store)),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: contactController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Nomor Kontak', prefixIcon: Icon(Icons.phone)),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal', style: TextStyle(color: Colors.grey))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF03A9F4)),
              onPressed: () async {
                if (nameController.text.isNotEmpty && contactController.text.isNotEmpty) {
                  Map<String, dynamic> data = {
                    'nama': nameController.text,
                    'kontak': contactController.text,
                  };

                  if (isEdit) {
                    await DbHelperSupplier.updateSupplier(data, existingData['id']);
                    await LogHelper.addLog("Mengedit kontak supplier: ${nameController.text}");
                  } else {
                    await DbHelperSupplier.insertSupplier(data);
                    await LogHelper.addLog("Menambah supplier fashion baru: ${nameController.text}");
                  }

                  _refreshData(); 
                  if (!mounted) return;
                  Navigator.pop(context);
                }
              },
              child: const Text('Simpan', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FB),
      appBar: AppBar(
        title: const Text('Daftar Supplier Fashion', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF03A9F4),
        elevation: 0,
      ),
      body: listSupplier.isEmpty
          ? const Center(child: Text('Belum ada data supplier/konveksi.'))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: listSupplier.length,
              itemBuilder: (context, index) {
                final item = listSupplier[index]; 
                return Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  margin: const EdgeInsets.only(bottom: 15),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    leading: CircleAvatar(
                      backgroundColor: Colors.orange.shade50,
                      child: const Icon(Icons.local_shipping, color: Colors.orange),
                    ),
                    title: Text(item['nama'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(item['kontak']),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showFormDialog(existingData: item)),
                        IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteSupplier(item['id'], item['nama'])),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF03A9F4),
        onPressed: () => _showFormDialog(), 
        icon: const Icon(Icons.add),
        label: const Text('Tambah', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}