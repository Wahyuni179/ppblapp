import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../helpers/log_helper.dart';

class RackPage extends StatefulWidget {
  const RackPage({Key? key}) : super(key: key);

  @override
  _RackPageState createState() => _RackPageState();
}

class _RackPageState extends State<RackPage> {
  List<Map<String, dynamic>> listRak = [];

  final List<String> kategoriList = [
    'Bahan Baku (Kain/Benang)', 
    'Pakaian Jadi (Gudang Utama)', 
    'Display Toko (Gantungan/Patung)', 
    'Packaging (Box/Polymailer)'
  ];
  
  final List<Color> warnaList = [Colors.red, Colors.blue, Colors.green, Colors.orange, Colors.purple];

  @override
  void initState() {
    super.initState();
    _loadRakData();
  }

  Future<void> _loadRakData() async {
    final prefs = await SharedPreferences.getInstance();
    String? dataString = prefs.getString('dataRak');
    
    try {
      if (dataString != null) {
        List<dynamic> decoded = jsonDecode(dataString);
        setState(() {
          listRak = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
        });
      } else {
        _setInitialData();
      }
    } catch (e) {
      _setInitialData();
    }
  }

  void _setInitialData() {
    setState(() {
      listRak = [
        {"nama": "Gudang Atasan (Kemeja)", "kategori": "Pakaian Jadi (Gudang Utama)", "warna": Colors.blue.value},
        {"nama": "Etalase Depan (Dress)", "kategori": "Display Toko (Gantungan/Patung)", "warna": Colors.purple.value}
      ];
    });
  }

  Future<void> _saveRakData() async {
    final prefs = await SharedPreferences.getInstance();
    String dataString = jsonEncode(listRak);
    await prefs.setString('dataRak', dataString);
  }

  void _deleteRak(int index) async {
    String namaRak = listRak[index]['nama'].toString();
    setState(() => listRak.removeAt(index));
    await _saveRakData();
    await LogHelper.addLog("Menghapus lokasi penyimpanan: $namaRak");
    
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data rak berhasil dihapus!'), backgroundColor: Colors.red),
    );
  }

  void _showFormDialog({int? index}) {
    final isEdit = index != null;
    final nameController = TextEditingController(text: isEdit ? listRak[index]['nama'].toString() : '');
    
    // --- KUNCI ANTI-ERROR ADA DI SINI ---
    // 1. Ambil data lama yang tersimpan
    String savedKategori = isEdit ? listRak[index]['kategori'].toString() : kategoriList[0];
    
    // 2. Cek apakah data lama masih ada di daftar baru? Jika tidak ada, pakai default (urutan pertama)
    String selectedKategori = kategoriList.contains(savedKategori) ? savedKategori : kategoriList[0];
    // ------------------------------------

    int selectedWarna = warnaList[0].value;
    if (isEdit) {
      selectedWarna = int.tryParse(listRak[index]['warna'].toString()) ?? warnaList[0].value;
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              title: Text(isEdit ? 'Edit Penyimpanan' : 'Tambah Lokasi Baru', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Nama Rak/Etalase', prefixIcon: Icon(Icons.shelves)),
                  ),
                  const SizedBox(height: 15),
                  DropdownButtonFormField<String>(
                    value: selectedKategori,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Kategori Gudang', prefixIcon: Icon(Icons.category)),
                    items: kategoriList.map((String val) {
                      return DropdownMenuItem(value: val, child: Text(val, style: const TextStyle(fontSize: 13)));
                    }).toList(),
                    onChanged: (newValue) {
                      if (newValue != null) setStateDialog(() => selectedKategori = newValue);
                    },
                  ),
                  const SizedBox(height: 15),
                  const Text('Label Warna:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: warnaList.map((color) {
                      bool isSelected = selectedWarna == color.value;
                      return GestureDetector(
                        onTap: () => setStateDialog(() => selectedWarna = color.value),
                        child: CircleAvatar(
                          radius: 15,
                          backgroundColor: color,
                          child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 16) : null,
                        ),
                      );
                    }).toList(),
                  )
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal', style: TextStyle(color: Colors.grey))),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF03A9F4)),
                  onPressed: () async {
                    if (nameController.text.isNotEmpty) {
                      setState(() {
                        if (isEdit) {
                          listRak[index] = {"nama": nameController.text, "kategori": selectedKategori, "warna": selectedWarna};
                        } else {
                          listRak.add({"nama": nameController.text, "kategori": selectedKategori, "warna": selectedWarna});
                        }
                      });
                      await _saveRakData();
                      await LogHelper.addLog(isEdit ? "Mengedit layout gudang: ${nameController.text}" : "Menambahkan lokasi gudang: ${nameController.text}");
                      
                      if (!mounted) return;
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Simpan', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          }
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FB),
      appBar: AppBar(
        title: const Text('Tata Letak Butik & Gudang', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF03A9F4),
        elevation: 0,
      ),
      body: listRak.isEmpty
          ? const Center(child: Text('Belum ada data rak penyimpanan.'))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: listRak.length,
              itemBuilder: (context, index) {
                
                int colorValue = int.tryParse(listRak[index]['warna'].toString()) ?? Colors.grey.value;
                Color tileColor = Color(colorValue); 
                
                return Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: BorderSide(color: tileColor.withOpacity(0.5), width: 1), 
                  ),
                  margin: const EdgeInsets.only(bottom: 15),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: tileColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                      child: Icon(Icons.all_inbox_rounded, color: tileColor),
                    ),
                    title: Text(listRak[index]['nama'].toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(listRak[index]['kategori'].toString(), style: const TextStyle(fontSize: 12)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.edit, color: Colors.blue, size: 20), onPressed: () => _showFormDialog(index: index)),
                        IconButton(icon: const Icon(Icons.delete, color: Colors.red, size: 20), onPressed: () => _deleteRak(index)),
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
        label: const Text('Tambah Lokasi', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}