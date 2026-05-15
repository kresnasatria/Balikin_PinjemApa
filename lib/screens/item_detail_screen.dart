import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/item_model.dart';
import '../services/item_provider.dart';
import 'home_screen.dart';

class ItemDetailScreen extends StatelessWidget {
  final LentItem item;
  const ItemDetailScreen({super.key, required this.item});

  static const Color primaryTeal = Color(0xFF0B7B69);

  @override
  Widget build(BuildContext context) {
    final statusColor = item.isReturned ? Colors.green : item.isOverdue ? const Color(0xFFD32F2F) : primaryTeal;
    final statusText = item.isReturned ? 'Dikembalikan' : item.isOverdue ? 'Terlambat' : 'Dipinjam';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F8),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // AppBar
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 12),
                  const Text('Detail Barang', style: TextStyle(color: primaryTeal, fontSize: 20, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  if (!item.isReturned) ...[
                    IconButton(
                      icon: Icon(Icons.delete_outline, color: Colors.red[400]),
                      onPressed: () => _confirmDelete(context),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 24),

              // Hero Card
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: primaryTeal.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: item.isReturned ? const Color(0xFFE8F5E9) : item.isOverdue ? const Color(0xFFFFEBEE) : const Color(0xFFE0F2F1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(statusText, style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 16),
                    const Icon(Icons.inventory_2, color: primaryTeal, size: 64),
                    const SizedBox(height: 8),
                    Text(item.name, style: const TextStyle(color: primaryTeal, fontSize: 24, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Borrower Card
              _buildCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: primaryTeal.withOpacity(0.2),
                      child: Text(item.borrower[0].toUpperCase(), style: const TextStyle(color: primaryTeal, fontWeight: FontWeight.bold, fontSize: 20)),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PEMINJAM', style: TextStyle(color: Colors.grey[500], fontSize: 10, fontWeight: FontWeight.bold)),
                        Text(item.borrower, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        if (item.borrowerContact.isNotEmpty)
                          Text(item.borrowerContact, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Info Row
              Row(
                children: [
                  Expanded(child: _buildInfoTile('DIPINJAM', DateFormat('d MMM yyyy').format(item.borrowedDate), primaryTeal, const Color(0xFFE0F2F1))),
                  const SizedBox(width: 16),
                  Expanded(child: _buildInfoTile('BATAS KEMBALI', DateFormat('d MMM yyyy').format(item.dueDate), statusColor, item.isOverdue ? const Color(0xFFFFEBEE) : const Color(0xFFF3E5F5))),
                ],
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(child: _buildInfoTile('KONDISI', item.condition, Colors.orange[800]!, const Color(0xFFFFF3E0))),
                  const SizedBox(width: 16),
                  Expanded(child: _buildInfoTile(
                    'STATUS',
                    item.isReturned ? 'Selesai' : item.isOverdue ? '${item.daysLeft.abs()} hari terlambat' : '${item.daysLeft} hari lagi',
                    statusColor,
                    item.isReturned ? const Color(0xFFE8F5E9) : item.isOverdue ? const Color(0xFFFFEBEE) : const Color(0xFFE0F2F1),
                  )),
                ],
              ),

              if (item.notes.isNotEmpty) ...[
                const SizedBox(height: 16),
                _buildCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('CATATAN', style: TextStyle(color: Colors.grey[500], fontSize: 10, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(item.notes, style: const TextStyle(fontSize: 14, height: 1.5)),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Action Button
              if (!item.isReturned)
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: () => _markReturned(context),
                    icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                    label: const Text('Tandai Sudah Dikembalikan', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryTeal,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, color: Colors.green),
                      SizedBox(width: 8),
                      Text('Barang sudah dikembalikan', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: child,
    );
  }

  Widget _buildInfoTile(String label, String value, Color valueColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: valueColor.withOpacity(0.7), fontSize: 10, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: valueColor, fontSize: 15, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _markReturned(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: Text('Tandai "${item.name}" sudah dikembalikan?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: primaryTeal),
            child: const Text('Ya', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<ItemProvider>().markReturned(item.id);
      Navigator.pop(context);
    }
  }

  void _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Barang'),
        content: Text('Yakin ingin menghapus "${item.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<ItemProvider>().deleteItem(item.id);
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const HomeScreen()), (r) => false);
    }
  }
}
