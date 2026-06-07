import 'package:flutter/material.dart';
import 'db_helper.dart';

class AppProvider extends ChangeNotifier {
  int tabIndex = 0;

  List<Map<String, dynamic>> productList = [];
  List<Map<String, dynamic>> orderList = [];
  List<Map<String, dynamic>> categoryList = [];
  List<Map<String, dynamic>> customerList = [];

  AppProvider() {
    loadAllData();
  }

  void setTab(int index) {
    tabIndex = index;
    notifyListeners();
  }

  // --- FUNGSI LOAD SEMUA DATA ---
  Future<void> loadAllData() async {
    productList = await DBHelper.getData('products');
    orderList   = await DBHelper.getData('orders');
    categoryList = await DBHelper.getData('categories');
    customerList = await DBHelper.getData('customers');
    notifyListeners();
  }

  // --- CRUD PRODUK ---
  Future<void> addProduct(String name, int stock) async {
    await DBHelper.insertData('products', {'name': name, 'stock': stock});
    await loadAllData();
  }

  Future<void> deleteProduct(int id) async {
    await DBHelper.deleteData('products', id);
    await loadAllData();
  }

  /// UPDATE stok produk (dipakai di StockOrderPage)
  Future<void> updateProductStock(int id, int newStock) async {
    await DBHelper.updateData('products', id, {'stock': newStock});
    await loadAllData();
  }

  // --- CRUD PESANAN ---
  Future<void> addOrder(String customer, int total) async {
    await DBHelper.insertData('orders', {
      'customer': customer,
      'total': total,
      'status': 'Diproses',
    });
    await loadAllData();
  }

  /// UPDATE status pesanan → 'Selesai' atau 'Dibatalkan' (dipakai di SwipeConfirmCard)
  Future<void> updateOrderStatus(int id, String status) async {
    await DBHelper.updateData('orders', id, {'status': status});
    await loadAllData();
  }

  // --- CRUD KATEGORI (Anggota 1) ---
  Future<void> addCategory(String name) async {
    await DBHelper.insertData('categories', {'name': name});
    await loadAllData();
  }

  Future<void> deleteCategory(int id) async {
    await DBHelper.deleteData('categories', id);
    await loadAllData();
  }

  // --- CRUD PELANGGAN (Anggota 2) ---
  Future<void> addCustomer(String name, String phone, String address) async {
    await DBHelper.insertData('customers', {'name': name, 'phone': phone, 'address': address});
    await loadAllData();
  }

  Future<void> deleteCustomer(int id) async {
    await DBHelper.deleteData('customers', id);
    await loadAllData();
  }
}
