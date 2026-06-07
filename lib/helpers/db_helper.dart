import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;
  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  static Future<Database> initDB() async {
    String path = join(await getDatabasesPath(), 'stocksync.db');
    return await openDatabase(path, version: 1, onCreate: (db, version) async {
      // 6 Tabel Asli (Wajib untuk memenuhi syarat 6 CRUD Tugas Besar)
      await db.execute('CREATE TABLE products (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, stock INTEGER)');
      await db.execute('CREATE TABLE categories (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT)');
      await db.execute('CREATE TABLE orders (id INTEGER PRIMARY KEY AUTOINCREMENT, customer TEXT, total INTEGER, status TEXT)');
      await db.execute('CREATE TABLE notifications (id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT)');
      await db.execute('CREATE TABLE stores (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT)');
      await db.execute('CREATE TABLE logs (id INTEGER PRIMARY KEY AUTOINCREMENT, action TEXT)');
      
      // Tabel Tambahan untuk Fitur Autentikasi (Login & Register)
      await db.execute('CREATE TABLE users (id INTEGER PRIMARY KEY AUTOINCREMENT, username TEXT UNIQUE, password TEXT)');
      await db.execute('CREATE TABLE customers (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, phone TEXT, address TEXT)');
    });
  }

  // Generic Helper untuk fungsi CRUD (Create, Read, Update, Delete)
  static Future<int> insertData(String table, Map<String, dynamic> data) async {
    final db = await database; return await db.insert(table, data);
  }
  static Future<List<Map<String, dynamic>>> getData(String table) async {
    final db = await database; return await db.query(table);
  }
  static Future<int> updateData(String table, int id, Map<String, dynamic> data) async {
    final db = await database; return await db.update(table, data, where: 'id = ?', whereArgs: [id]);
  }
  static Future<int> deleteData(String table, int id) async {
    final db = await database; return await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  // FUNGSI KHUSUS UNTUK MENGECEK LOGIN
  static Future<bool> loginUser(String username, String password) async {
    final db = await database;
    var result = await db.query('users', where: 'username = ? AND password = ?', whereArgs: [username, password]);
    return result.isNotEmpty; // Akan mereturn true jika user ditemukan di database
  }
}