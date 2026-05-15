import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/item_provider.dart';
import 'home_screen.dart';
import 'add_item_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  static const Color primaryTeal = Color(0xFF0B7B69);

  @override
  Widget build(BuildContext context) {
    return Consumer<ItemProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF7F9F8),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(color: primaryTeal, borderRadius: BorderRadius.circular(10)),
                            child: const Icon(Icons.inventory_2, color: Colors.white, size: 24),
                          ),
                          const SizedBox(width: 12),
                          const Text('Pinjem Apa', style: TextStyle(color: primaryTeal, fontSize: 22, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  const Text('Profil & Pengaturan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Kelola preferensi dan data Anda.', style: TextStyle(color: Colors.grey, fontSize: 13)),
                  const SizedBox(height: 30),

                  // Stats
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [primaryTeal, Color(0xFF0A6557)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStat('${provider.activeItems.length}', 'Aktif'),
                        _buildStat('${provider.overdueItems.length}', 'Terlambat'),
                        _buildStat('${provider.returnedItems.length}', 'Dikembalikan'),
                        _buildStat('${provider.items.length}', 'Total'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Menu Items
                  _buildMenuSection('Aplikasi', [
                    _buildMenuTile(Icons.info_outline, 'Tentang Aplikasi', () {
                      showAboutDialog(
                        context: context,
                        applicationName: 'Pinjem Apa',
                        applicationVersion: '1.0.0',
                        applicationLegalese: '© 2024 BalikinId',
                        children: [const Text('Aplikasi untuk melacak barang yang Anda pinjamkan kepada orang lain.')],
                      );
                    }),
                    _buildMenuTile(Icons.delete_sweep_outlined, 'Hapus Semua Data', () => _confirmClearAll(context, provider), isDestructive: true),
                  ]),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.home, 'Home', false, () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()))),
                _buildNavItem(Icons.add_circle_outline, 'Tambah', false, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddItemScreen()))),
                _buildNavItem(Icons.person, 'Profil', true, () {}),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStat(String count, String label) {
    return Column(
      children: [
        Text(count, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _buildMenuSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.w600)),
        ),
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildMenuTile(IconData icon, String label, VoidCallback onTap, {bool isDestructive = false}) {
    final color = isDestructive ? Colors.red : Colors.black87;
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.red : Colors.grey[700]),
      title: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
      trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
      onTap: onTap,
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: isActive ? const EdgeInsets.symmetric(horizontal: 20, vertical: 8) : const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: isActive ? BoxDecoration(color: primaryTeal, borderRadius: BorderRadius.circular(20)) : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isActive ? Colors.white : Colors.grey, size: isActive ? 20 : 24),
            if (isActive) const SizedBox(height: 2),
            Text(label, style: TextStyle(color: isActive ? Colors.white : Colors.grey, fontSize: isActive ? 12 : 11, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
      ),
    );
  }

  void _confirmClearAll(BuildContext context, ItemProvider provider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Semua Data'),
        content: const Text('Semua data barang pinjaman akan dihapus permanen. Lanjutkan?'),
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
    if (confirmed == true) {
      for (final item in List.from(provider.items)) {
        await provider.deleteItem(item.id);
      }
    }
  }
}
