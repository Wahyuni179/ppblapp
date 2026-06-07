import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../helpers/app_provider.dart';
import '../helpers/log_helper.dart';

class CustomerPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final addressController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('Buku Pelanggan', style: TextStyle(fontWeight: FontWeight.bold))),
      body: provider.customerList.isEmpty
          ? const Center(child: Text("Belum ada data pelanggan."))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.customerList.length,
              itemBuilder: (context, index) {
                final cus = provider.customerList[index];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(backgroundColor: Color(0xFF03A9F4), child: Icon(Icons.person, color: Colors.white)),
                    title: Text(cus['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${cus['phone']}\n${cus['address']}'),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => provider.deleteCustomer(cus['id']),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF03A9F4),
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text('Pelanggan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (context) => Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Tambah Pelanggan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Nama Lengkap', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  TextField(controller: phoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'No. HP', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  TextField(controller: addressController, decoration: const InputDecoration(labelText: 'Alamat', border: OutlineInputBorder())),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF03A9F4), foregroundColor: Colors.white),
                      onPressed: () {
                        if (nameController.text.isNotEmpty) {
                          provider.addCustomer(nameController.text, phoneController.text, addressController.text);
                          Navigator.pop(context);
                        }
                      },
                      child: const Text('Simpan'),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}