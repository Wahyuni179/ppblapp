import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DbHelperSupplier {
  static Database? _db;

  static Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  static Future<Database> initDb() async {
    String path = join(await getDatabasesPath(), 'supplier_fashion.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE suppliers (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT,
            kontak TEXT
          )
        ''');
      },
    );
  }

  static Future<int> insertSupplier(Map<String, dynamic> data) async {
    Database dbClient = await db;
    return await dbClient.insert('suppliers', data);
  }

  static Future<List<Map<String, dynamic>>> getSuppliers() async {
    Database dbClient = await db;
    return await dbClient.query('suppliers', orderBy: 'id DESC');
  }

  static Future<int> updateSupplier(Map<String, dynamic> data, int id) async {
    Database dbClient = await db;
    return await dbClient.update('suppliers', data, where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> deleteSupplier(int id) async {
    Database dbClient = await db;
    return await dbClient.delete('suppliers', where: 'id = ?', whereArgs: [id]);
  }
}