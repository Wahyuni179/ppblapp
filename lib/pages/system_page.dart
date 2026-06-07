import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/prefs_helper.dart';
import '../helpers/log_helper.dart'; 
import '../widgets/marketplace_card.dart';
import '../widgets/crud_forms.dart'; 
import 'supplier_page.dart'; 
import 'rack_page.dart'; 

class SystemPage extends StatefulWidget {
  const SystemPage({Key? key}) : super(key: key);

  @override
  _SystemPageState createState() => _SystemPageState();
}

class _SystemPageState extends State<SystemPage> {
  String businessName = "Pinkeast Apparel";
  String businessDesc = "Fashion & Clothing Lokal";

  bool isAutoSync = false;
  bool isSoundNotif = false;
  int stockLimit = 5;
  
  // 1. TAMBAH VARIABEL UNTUK MARKETPLACE BARU
  String lastSyncTokopedia = "Belum sinkron";
  String lastSyncShopee = "Belum sinkron";
  String lastSyncLazada = "Belum sinkron";
  String lastSyncTiktok = "Belum sinkron";

  List<String> listKasir = []; 
  List<String> activityLogs = []; 

  @override
  void initState() {
    super.initState();
    _loadSystemSettings(); 
  }

  Future<void> _loadSystemSettings() async {
    bool autoSync = await PrefsHelper.getAutoSync();
    bool soundNotif = await PrefsHelper.getSoundNotif();
    
    // 2. TARIK DATA SINKRONISASI DARI MEMORI
    String syncTok = await PrefsHelper.getLastSync('Tokopedia');
    String syncSho = await PrefsHelper.getLastSync('Shopee');
    String syncLaz = await PrefsHelper.getLastSync('Lazada');
    String syncTik = await PrefsHelper.getLastSync('TikTok');
    
    final prefs = await SharedPreferences.getInstance();
    String savedBizName = prefs.getString('bizName') ?? "Pinkeast Apparel";
    String savedBizDesc = prefs.getString('bizDesc') ?? "Fashion & Clothing Lokal";
    List<String> savedKasir = prefs.getStringList('dataKasir') ?? ['Naura (Owner)'];
    
    List<String> savedLogs = await LogHelper.getLogs();

    setState(() {
      businessName = savedBizName;
      businessDesc = savedBizDesc;
      isAutoSync = autoSync;
      isSoundNotif = soundNotif;
      lastSyncTokopedia = syncTok;
      lastSyncShopee = syncSho;
      lastSyncLazada = syncLaz; // Update state Lazada
      lastSyncTiktok = syncTik; // Update state TikTok
      listKasir = savedKasir;
      activityLogs = savedLogs;
    });
  }

  void _showEditProfileDialog() {
    final nameController = TextEditingController(text: businessName);
    final descController = TextEditingController(text: businessDesc);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text('Edit Profil Bisnis', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Nama Butik/Toko', prefixIcon: Icon(Icons.storefront))),
              const SizedBox(height: 10),
              TextField(controller: descController, decoration: const InputDecoration(labelText: 'Slogan/Deskripsi', prefixIcon: Icon(Icons.description))),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal', style: TextStyle(color: Colors.grey))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF03A9F4)),
              onPressed: () async {
                if (nameController.text.isNotEmpty) {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('bizName', nameController.text);
                  await prefs.setString('bizDesc', descController.text);
                  
                  setState(() {
                    businessName = nameController.text;
                    businessDesc = descController.text;
                  });
                  
                  await LogHelper.addLog("Memperbarui profil butik menjadi $businessName");
                  if (!mounted) return;
                  Navigator.pop(context);
                  
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil toko berhasil diperbarui!'), backgroundColor: Colors.green));
                }
              },
              child: const Text('Simpan', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveKasirData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('dataKasir', listKasir);
  }

  void _deleteKasir(int index) async {
    String deletedName = listKasir[index];
    setState(() => listKasir.removeAt(index));
    await _saveKasirData();
    await LogHelper.addLog("Menghapus akun staff: $deletedName"); 
    
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Akun staff dihapus!'), backgroundColor: Colors.red));
  }

  Future<void> _handleSync(String marketplace) async {
    String timeString = "Terakhir: ${DateFormat('HH:mm').format(DateTime.now())}";
    await PrefsHelper.setLastSync(marketplace, timeString);
    
    // 3. LOGIKA UNTUK MENANGKAP MARKETPLACE BARU
    setState(() {
      if (marketplace == 'Tokopedia') lastSyncTokopedia = timeString;
      if (marketplace == 'Shopee') lastSyncShopee = timeString;
      if (marketplace == 'Lazada') lastSyncLazada = timeString;
      if (marketplace == 'TikTok') lastSyncTiktok = timeString;
    });
    
    await LogHelper.addLog("Menyinkronkan inventaris dengan $marketplace"); 
    
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Katalog $marketplace ditarik!'), backgroundColor: Colors.green));
  }

  void _showActivityLog() async {
    List<String> freshLogs = await LogHelper.getLogs();
    setState(() { activityLogs = freshLogs; });

    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.6, 
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Log Aktivitas Sistem', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context))
                ],
              ),
              const Divider(),
              Expanded(
                child: activityLogs.isEmpty 
                  ? const Center(child: Text("Belum ada aktivitas.", style: TextStyle(color: Colors.grey)))
                  : ListView.separated(
                      itemCount: activityLogs.length,
                      separatorBuilder: (context, index) => const Divider(height: 1, color: Color(0xFFEEEEEE)),
                      itemBuilder: (context, index) {
                        List<String> parts = activityLogs[index].split('|');
                        String waktu = parts[0];
                        String pesan = parts.length > 1 ? parts[1] : '';

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue.shade50,
                            child: const Icon(Icons.history, color: Colors.blue, size: 20),
                          ),
                          title: Text(pesan, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          subtitle: Text(waktu, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        );
                      },
                    ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FB), 
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Profil Bisnis', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 10),
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: ListTile(
                leading: CircleAvatar(backgroundColor: Colors.pink.shade50, child: const Icon(Icons.checkroom, color: Colors.pink)),
                title: Text(businessName, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(businessDesc),
                trailing: IconButton(icon: const Icon(Icons.edit_outlined, color: Colors.blue), onPressed: _showEditProfileDialog),
              ),
            ),
            const SizedBox(height: 25),

            const Text('Manajemen Operasional', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 10),
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              color: Colors.white,
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.local_shipping, color: Colors.orange),
                ),
                title: const Text('Daftar Konveksi & Supplier', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: const Text('Kelola data pabrik pakaian & bahan', style: TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SupplierPage())),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              color: Colors.white,
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.purple.shade50, borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.door_sliding_outlined, color: Colors.purple),
                ),
                title: const Text('Tata Letak Butik & Gudang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: const Text('Kelola lokasi display & penyimpanan', style: TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RackPage())),
              ),
            ),
            const SizedBox(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Manajemen Staff Toko', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                TextButton.icon(
                  icon: const Icon(Icons.add_circle, color: Color(0xFF03A9F4)),
                  label: const Text('Tambah', style: TextStyle(color: Color(0xFF03A9F4), fontWeight: FontWeight.bold)),
                  onPressed: () {
                    CrudForms.showKasirForm(context, onSave: (newName) async {
                      setState(() => listKasir.add(newName));
                      await _saveKasirData();
                      await LogHelper.addLog("Menambahkan staff baru: $newName");
                    });
                  },
                )
              ],
            ),
            const SizedBox(height: 5),
            Card(
              elevation: 1,
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: listKasir.isEmpty
                  ? const Padding(padding: EdgeInsets.all(20.0), child: Center(child: Text('Belum ada staff terdaftar.')))
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: listKasir.length,
                      separatorBuilder: (context, index) => const Divider(height: 1, color: Color(0xFFEEEEEE)),
                      itemBuilder: (context, index) {
                        return ListTile(
                          leading: const Icon(Icons.person_outline, color: Colors.grey),
                          title: Text(listKasir[index], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_note, color: Colors.blue),
                                onPressed: () {
                                  CrudForms.showKasirForm(
                                    context, 
                                    initialName: listKasir[index], 
                                    onSave: (updatedName) async {
                                      String oldName = listKasir[index];
                                      setState(() => listKasir[index] = updatedName);
                                      await _saveKasirData();
                                      await LogHelper.addLog("Mengubah data staff $oldName menjadi $updatedName");
                                    }
                                  );
                                }, 
                              ),
                              IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => _deleteKasir(index)),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 25),

            const Text('Koneksi e-Commerce', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 15),
            
            // 4. GRID MARKETPLACE (SEKARANG JADI 4 KOTAK)
            Column(
              children: [
                // Baris Pertama
                Row(
                  children: [
                    Expanded(child: MarketplaceCard(name: 'Tokopedia', initial: 'T', color: Colors.green, lastSync: lastSyncTokopedia, onDoubleTap: () => _handleSync('Tokopedia'))),
                    const SizedBox(width: 15),
                    Expanded(child: MarketplaceCard(name: 'Shopee', initial: 'S', color: Colors.orange, lastSync: lastSyncShopee, onDoubleTap: () => _handleSync('Shopee'))),
                  ],
                ),
                const SizedBox(height: 15), // Jarak ke baris kedua
                // Baris Kedua
                Row(
                  children: [
                    Expanded(child: MarketplaceCard(name: 'Lazada', initial: 'L', color: Colors.blue.shade800, lastSync: lastSyncLazada, onDoubleTap: () => _handleSync('Lazada'))),
                    const SizedBox(width: 15),
                    Expanded(child: MarketplaceCard(name: 'TikTok Shop', initial: 'TK', color: Colors.black, lastSync: lastSyncTiktok, onDoubleTap: () => _handleSync('TikTok'))),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 25),
            
            const Text('Pengaturan Sistem App', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 10),
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              color: Colors.white,
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Auto-Sync Inventaris', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: const Text('Update stok otomatis saat ada pesanan', style: TextStyle(fontSize: 12)),
                    value: isAutoSync,
                    activeColor: const Color(0xFF03A9F4),
                    onChanged: (value) async {
                      setState(() => isAutoSync = value);
                      await PrefsHelper.setAutoSync(value);
                      await LogHelper.addLog(value ? "Mengaktifkan auto-sync inventaris" : "Mematikan auto-sync");
                    },
                  ),
                  const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  SwitchListTile(
                    title: const Text('Peringatan Suara', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: const Text('Bunyikan notifikasi saat ada checkout', style: TextStyle(fontSize: 12)),
                    value: isSoundNotif,
                    activeColor: const Color(0xFF03A9F4),
                    onChanged: (value) async {
                      setState(() => isSoundNotif = value);
                      await PrefsHelper.setSoundNotif(value);
                      await LogHelper.addLog(value ? "Mengaktifkan notifikasi suara" : "Mematikan notifikasi suara");
                    },
                  ),
                  const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  ListTile(
                    title: const Text('Peringatan Stok Tipis', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: const Text('Batas sisa pakaian untuk re-stock', style: TextStyle(fontSize: 12)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.remove_circle_outline, color: Colors.red), onPressed: () async {
                          if (stockLimit > 1) { setState(() => stockLimit--); await LogHelper.addLog("Mengubah batas sisa pakaian menjadi $stockLimit pcs"); }
                        }),
                        Text('$stockLimit', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        IconButton(icon: const Icon(Icons.add_circle_outline, color: Colors.green), onPressed: () async {
                          if (stockLimit < 20) { setState(() => stockLimit++); await LogHelper.addLog("Mengubah batas sisa pakaian menjadi $stockLimit pcs"); }
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            const Text('Audit & Keamanan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 10),
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              color: Colors.white,
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.manage_search_rounded, color: Colors.blue),
                ),
                title: const Text('Lihat Log Aktivitas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: const Text('Pantau seluruh pergerakan kasir/staff', style: TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                onTap: _showActivityLog, 
              ),
            ),
            const SizedBox(height: 30), 
          ],
        ),
      ),
    );
  }
}