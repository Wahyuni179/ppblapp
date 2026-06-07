import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/app_provider.dart';
import '../widgets/swipe_confirm_card.dart';

/// Halaman utama Anggota Kamu: Kelola Stok Barang + Proses Pemesanan
/// SharedPreferences keys:
///   - 'stock_filter_min'     → filter tampilkan produk dengan stok >= nilai ini
///   - 'order_status_filter'  → filter status pesanan terakhir yang dipilih user
class StockOrderPage extends StatefulWidget {
  const StockOrderPage({Key? key}) : super(key: key);

  @override
  State<StockOrderPage> createState() => _StockOrderPageState();
}

class _StockOrderPageState extends State<StockOrderPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  // SharedPreferences state
  int _stockFilterMin = 0;          // key: 'stock_filter_min'
  String _orderStatusFilter = 'Semua'; // key: 'order_status_filter'

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _loadPrefs();
  }

  // ── LOAD SharedPreferences ──────────────────────────────────────────────────
  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _stockFilterMin = prefs.getInt('stock_filter_min') ?? 0;
      _orderStatusFilter = prefs.getString('order_status_filter') ?? 'Semua';
    });
  }

  Future<void> _saveStockFilter(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('stock_filter_min', value);
    setState(() => _stockFilterMin = value);
  }

  Future<void> _saveOrderStatusFilter(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('order_status_filter', value);
    setState(() => _orderStatusFilter = value);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F8FF),
      body: Column(
        children: [
          // ── Tab Bar ────────────────────────────────────────────────────────
          Container(
            color: const Color(0xFF03A9F4),
            child: TabBar(
              controller: _tabCtrl,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              tabs: const [
                Tab(icon: Icon(Icons.inventory_2_rounded), text: 'Stok Barang'),
                Tab(icon: Icon(Icons.receipt_long_rounded), text: 'Proses Pesanan'),
              ],
            ),
          ),
          // ── Tab Views ─────────────────────────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _StokTab(
                  stockFilterMin: _stockFilterMin,
                  onFilterChanged: _saveStockFilter,
                ),
                _PesananTab(
                  statusFilter: _orderStatusFilter,
                  onFilterChanged: _saveOrderStatusFilter,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  TAB 1 — KELOLA STOK BARANG
// ═══════════════════════════════════════════════════════════════════════════════
class _StokTab extends StatelessWidget {
  final int stockFilterMin;
  final ValueChanged<int> onFilterChanged;

  const _StokTab({
    required this.stockFilterMin,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    // Filter berdasarkan SharedPreferences: tampilkan stok >= stockFilterMin
    final filtered = provider.productList
        .where((p) => (p['stock'] as int? ?? 0) >= stockFilterMin)
        .toList();

    return Column(
      children: [
        // ── Header: filter + tombol tambah ───────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: _FilterChipRow(
                  selected: stockFilterMin,
                  options: const [0, 5, 10, 20],
                  labels: const ['Semua', 'Stok ≥5', 'Stok ≥10', 'Stok ≥20'],
                  onSelect: onFilterChanged,
                ),
              ),
              const SizedBox(width: 8),
              _AddButton(
                tooltip: 'Tambah Produk',
                onTap: () => _showAddProductDialog(context, provider),
              ),
            ],
          ),
        ),
        // ── Ringkasan stok menipis ────────────────────────────────────────────
        if (provider.productList.any((p) => (p['stock'] as int? ?? 0) <= 5))
          _LowStockBanner(
            count: provider.productList
                .where((p) => (p['stock'] as int? ?? 0) <= 5)
                .length,
          ),
        // ── Daftar produk ─────────────────────────────────────────────────────
        Expanded(
          child: filtered.isEmpty
              ? _EmptyState(
                  icon: Icons.inventory_2_outlined,
                  message: stockFilterMin > 0
                      ? 'Tidak ada produk dengan stok ≥$stockFilterMin'
                      : 'Belum ada produk.\nKetuk + untuk menambahkan.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: filtered.length,
                  itemBuilder: (ctx, i) {
                    final p = filtered[i];
                    return _StokCard(
                      id: p['id'] as int,
                      name: p['name'] as String? ?? '-',
                      stock: p['stock'] as int? ?? 0,
                      onEdit: () => _showEditStockDialog(ctx, provider, p),
                      onDelete: () => provider.deleteProduct(p['id'] as int),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showAddProductDialog(BuildContext ctx, AppProvider provider) {
    final nameCtrl = TextEditingController();
    final stockCtrl = TextEditingController();
    showDialog(
      context: ctx,
      builder: (_) => _FormDialog(
        title: 'Tambah Produk',
        fields: [
          _FieldConfig(ctrl: nameCtrl, label: 'Nama Produk', icon: Icons.label_outline),
          _FieldConfig(ctrl: stockCtrl, label: 'Jumlah Stok', icon: Icons.numbers, isNumber: true),
        ],
        onSave: () async {
          if (nameCtrl.text.trim().isEmpty) return;
          await provider.addProduct(
            nameCtrl.text.trim(),
            int.tryParse(stockCtrl.text) ?? 0,
          );
          Navigator.pop(ctx);
        },
      ),
    );
  }

  void _showEditStockDialog(
      BuildContext ctx, AppProvider provider, Map<String, dynamic> p) {
    final stockCtrl = TextEditingController(text: '${p['stock']}');
    showDialog(
      context: ctx,
      builder: (_) => _FormDialog(
        title: 'Update Stok: ${p['name']}',
        fields: [
          _FieldConfig(ctrl: stockCtrl, label: 'Stok Baru', icon: Icons.numbers, isNumber: true),
        ],
        onSave: () async {
          await provider.updateProductStock(
            p['id'] as int,
            int.tryParse(stockCtrl.text) ?? 0,
          );
          Navigator.pop(ctx);
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  TAB 2 — PROSES PESANAN
// ═══════════════════════════════════════════════════════════════════════════════
class _PesananTab extends StatelessWidget {
  final String statusFilter;
  final ValueChanged<String> onFilterChanged;

  const _PesananTab({
    required this.statusFilter,
    required this.onFilterChanged,
  });

  static const _statusOptions = ['Semua', 'Diproses', 'Selesai', 'Dibatalkan'];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    final filtered = statusFilter == 'Semua'
        ? provider.orderList
        : provider.orderList
            .where((o) => o['status'] == statusFilter)
            .toList();

    return Column(
      children: [
        // ── Filter status + tombol tambah ─────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: _FilterChipRow(
                  selected: _statusOptions.indexOf(statusFilter),
                  options: List.generate(_statusOptions.length, (i) => i),
                  labels: _statusOptions,
                  onSelect: (i) => onFilterChanged(_statusOptions[i]),
                ),
              ),
              const SizedBox(width: 8),
              _AddButton(
                tooltip: 'Tambah Pesanan',
                onTap: () => _showAddOrderDialog(context, provider),
              ),
            ],
          ),
        ),
        // ── Petunjuk swipe ────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Icon(Icons.swipe_right_alt_rounded, size: 14, color: Colors.green.shade400),
              const SizedBox(width: 4),
              Text('Geser kanan = Selesai',
                  style: TextStyle(fontSize: 11, color: Colors.green.shade600)),
              const SizedBox(width: 12),
              Icon(Icons.swipe_left_alt_rounded, size: 14, color: Colors.red.shade400),
              const SizedBox(width: 4),
              Text('Geser kiri = Batalkan',
                  style: TextStyle(fontSize: 11, color: Colors.red.shade600)),
            ],
          ),
        ),
        // ── Daftar pesanan dengan SwipeConfirmCard ────────────────────────────
        Expanded(
          child: filtered.isEmpty
              ? _EmptyState(
                  icon: Icons.receipt_long_outlined,
                  message: statusFilter == 'Semua'
                      ? 'Belum ada pesanan.\nKetuk + untuk menambahkan.'
                      : 'Tidak ada pesanan dengan status "$statusFilter".',
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: filtered.length,
                  itemBuilder: (ctx, i) {
                    final o = filtered[i];
                    return SwipeConfirmCard(
                      orderId: o['id'] as int,
                      customerName: o['customer'] as String? ?? '-',
                      totalHarga: o['total'] as int? ?? 0,
                      status: o['status'] as String? ?? 'Diproses',
                      onConfirm: () => provider.updateOrderStatus(
                        o['id'] as int, 'Selesai'),
                      onCancel: () => provider.updateOrderStatus(
                        o['id'] as int, 'Dibatalkan'),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showAddOrderDialog(BuildContext ctx, AppProvider provider) {
    final custCtrl = TextEditingController();
    final totalCtrl = TextEditingController();
    showDialog(
      context: ctx,
      builder: (_) => _FormDialog(
        title: 'Tambah Pesanan',
        fields: [
          _FieldConfig(ctrl: custCtrl, label: 'Nama Pelanggan', icon: Icons.person_outline),
          _FieldConfig(ctrl: totalCtrl, label: 'Total Harga (Rp)', icon: Icons.payments_outlined, isNumber: true),
        ],
        onSave: () async {
          if (custCtrl.text.trim().isEmpty) return;
          await provider.addOrder(
            custCtrl.text.trim(),
            int.tryParse(totalCtrl.text) ?? 0,
          );
          Navigator.pop(ctx);
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  WIDGET PENDUKUNG
// ═══════════════════════════════════════════════════════════════════════════════

/// Kartu produk dengan edit & delete
class _StokCard extends StatelessWidget {
  final int id;
  final String name;
  final int stock;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _StokCard({
    required this.id,
    required this.name,
    required this.stock,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isLow = stock <= 5;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: isLow ? Colors.red.shade50 : Colors.blue.shade50,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.inventory_2_rounded,
            color: isLow ? Colors.red.shade400 : const Color(0xFF03A9F4),
            size: 20,
          ),
        ),
        title: Text(name,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(
          isLow ? '⚠️ Stok menipis!' : 'Tersedia di gudang',
          style: TextStyle(
            fontSize: 11,
            color: isLow ? Colors.red.shade400 : Colors.grey.shade500,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: isLow ? Colors.red.shade400 : const Color(0xFF03A9F4),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '$stock unit',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 18, color: Colors.grey),
              onPressed: onEdit,
              tooltip: 'Edit stok',
            ),
            IconButton(
              icon: Icon(Icons.delete_outline,
                  size: 18, color: Colors.red.shade300),
              onPressed: onDelete,
              tooltip: 'Hapus produk',
            ),
          ],
        ),
      ),
    );
  }
}

/// Banner peringatan stok menipis
class _LowStockBanner extends StatelessWidget {
  final int count;
  const _LowStockBanner({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.red.shade400, size: 18),
          const SizedBox(width: 8),
          Text(
            '$count produk memiliki stok ≤ 5 unit. Segera restok!',
            style: TextStyle(
                color: Colors.red.shade700, fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

/// Filter chip horizontal scrollable
class _FilterChipRow extends StatelessWidget {
  final int selected;
  final List<int> options;
  final List<String> labels;
  final ValueChanged<int> onSelect;

  const _FilterChipRow({
    required this.selected,
    required this.options,
    required this.labels,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(options.length, (i) {
          final isSelected = options[i] == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onSelect(options[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF03A9F4)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF03A9F4)
                        : Colors.grey.shade300,
                  ),
                  boxShadow: isSelected
                      ? [BoxShadow(
                          color: const Color(0xFF03A9F4).withOpacity(0.3),
                          blurRadius: 6,
                        )]
                      : [],
                ),
                child: Text(
                  labels[i],
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey.shade600,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Tombol tambah (+)
class _AddButton extends StatelessWidget {
  final String tooltip;
  final VoidCallback onTap;
  const _AddButton({required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFF03A9F4),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.add, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}

/// Empty state reusable
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade400, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Dialog form generik ───────────────────────────────────────────────────────
class _FieldConfig {
  final TextEditingController ctrl;
  final String label;
  final IconData icon;
  final bool isNumber;
  _FieldConfig({
    required this.ctrl,
    required this.label,
    required this.icon,
    this.isNumber = false,
  });
}

class _FormDialog extends StatelessWidget {
  final String title;
  final List<_FieldConfig> fields;
  final VoidCallback onSave;

  const _FormDialog({
    required this.title,
    required this.fields,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: fields.map((f) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              controller: f.ctrl,
              keyboardType:
                  f.isNumber ? TextInputType.number : TextInputType.text,
              decoration: InputDecoration(
                labelText: f.label,
                prefixIcon: Icon(f.icon, color: const Color(0xFF03A9F4)),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: Color(0xFF03A9F4), width: 2),
                ),
              ),
            ),
          );
        }).toList(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal', style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF03A9F4),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: onSave,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
