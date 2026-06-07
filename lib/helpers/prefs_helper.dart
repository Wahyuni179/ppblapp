import 'package:shared_preferences/shared_preferences.dart';

class PrefsHelper {
  // --- KONFIGURASI AWAL (JANGAN DIHAPUS - MILIK SEMUA ANGGOTA) ---
  static Future<void> setAllDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('chartTheme', 'Light'); // Key 1 (A1)
    await prefs.setBool('isGrid', false);         // Key 2 (A1)
    await prefs.setString('adminName', 'Naura');  // Key 3 (A2)
    await prefs.setBool('showNotif', true);       // Key 4 (A2)
    await prefs.setBool('autoSync', false);       // Key 5 (A3)
    await prefs.setString('lastSync', 'N/A');     // Key 6 (A3)
  }

  // ==========================================================
  // --- TAMBAHAN FUNGSI UNTUK SYSTEM_PAGE (BAGIAN KAMU) ---
  // ==========================================================

  // 1. Fungsi Sinkronisasi Otomatis (Ini yang menghilangkan garis merah tadi)
  static Future<void> setAutoSync(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('autoSync', value);
  }

  static Future<bool> getAutoSync() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('autoSync') ?? false;
  }

  // 2. Fungsi Notifikasi Suara
  static Future<void> setSoundNotif(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('soundNotif', value);
  }

  static Future<bool> getSoundNotif() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('soundNotif') ?? false;
  }

  // 3. Fungsi Waktu Sinkronisasi Marketplace
  static Future<void> setLastSync(String marketplace, String time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('sync_$marketplace', time);
  }

  static Future<String> getLastSync(String marketplace) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('sync_$marketplace') ?? "Belum sinkron";
  }
}