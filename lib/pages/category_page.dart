import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../helpers/app_provider.dart';
import '../helpers/log_helper.dart';

class CategoryPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final nameController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Kategori', style: TextStyle(fontWeight: FontWeight.bold))),
      body: provider.categoryList.isEmpty
          ? const Center(child: Text("Belum ada kategori. Klik tombol +"))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.categoryList.length,
              itemBuilder: (context, index) {
                final cat = provider.categoryList[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.shade50,
                      child: const Icon(Icons.category, color: Color(0xFF03A9F4)),
                    ),
                    title: Text(cat['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => provider.deleteCategory(cat['id']),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF03A9F4),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Kategori Baru'),
              content: TextField(
                controller: nameController,
                decoration: const InputDecoration(hintText: 'Misal: Elektronik', border: OutlineInputBorder()),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF03A9F4), foregroundColor: Colors.white),
                  onPressed: () {
                    if (nameController.text.isNotEmpty) {
                      provider.addCategory(nameController.text);
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Simpan'),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}