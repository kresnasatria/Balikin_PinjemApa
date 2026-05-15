import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/item_provider.dart';
import '../models/item_model.dart';
import 'add_item_screen.dart';
import 'item_detail_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color primaryTeal = Color(0xFF0B7B69);
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _filterStatus = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ItemProvider>(
      builder: (context, provider, _) {
        final allItems = provider.items
            .where((item) {
              final matchSearch = item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                  item.borrower.toLowerCase().contains(_searchQuery.toLowerCase());
              if (_filterStatus == 'All') return matchSearch;
              if (_filterStatus == 'Active') return matchSearch && !item.isReturned;
              if (_filterStatus == 'Overdue') return matchSearch && item.isOverdue;
              if (_filterStatus == 'Returned') return matchSearch && item.isReturned;
              return matchSearch;
            })
            .toList();

        return Scaffold(
          backgroundColor: const Color(0xFFF7F9F8),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // AppBar
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: primaryTeal,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.inventory_2, color: Colors.white, size: 24),
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'Pinjem Apa',
                                  style: TextStyle(
                                    color: primaryTeal,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            Icon(Icons.notifications_none, color: Colors.grey[800], size: 28),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Dashboard Cards
                        Row(
                          children: [
                            Expanded(
                              child: _buildSummaryCard(
                                title: 'Dipinjamkan',
                                count: '${provider.activeItems.length}',
                                icon: Icons.arrow_outward,
                                bgColor: primaryTeal,
                                textColor: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildSummaryCard(
                                title: 'Terlambat',
                                count: '${provider.overdueItems.length}',
                                icon: Icons.error_outline,
                                bgColor: const Color(0xFFEEEEEE),
                                textColor: const Color(0xFFD32F2F),
                                titleColor: Colors.grey[700]!,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Search Bar
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (v) => setState(() => _searchQuery = v),
                            decoration: InputDecoration(
                              hintText: 'Cari barang atau peminjam...',
                              hintStyle: TextStyle(color: Colors.grey[400]),
                              prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _searchQuery = '');
                                      },
                                    )
                                  : null,
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Filter Chips
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: ['All', 'Active', 'Overdue', 'Returned'].map((s) {
                              final isSelected = _filterStatus == s;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  label: Text(s),
                                  selected: isSelected,
                                  onSelected: (_) => setState(() => _filterStatus = s),
                                  selectedColor: primaryTeal,
                                  labelStyle: TextStyle(
                                    color: isSelected ? Colors.white : Colors.grey[700],
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                  checkmarkColor: Colors.white,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // List Title
                        const Text(
                          'Daftar Barang',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Items or Empty State
                        if (allItems.isEmpty)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 40),
                              child: Column(
                                children: [
                                  Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey[300]),
                                  const SizedBox(height: 16),
                                  Text(
                                    _searchQuery.isNotEmpty ? 'Tidak ada hasil' : 'Belum ada barang dipinjamkan',
                                    style: TextStyle(color: Colors.grey[500], fontSize: 16),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Tekan tombol + untuk menambah barang',
                                    style: TextStyle(color: Colors.grey[400], fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          ...allItems.map((item) => _buildLentItemCard(context, item, provider)),

                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddItemScreen()),
            ),
            backgroundColor: primaryTeal,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            child: const Icon(Icons.add, color: Colors.white, size: 30),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          bottomNavigationBar: _buildBottomNav(context, 0),
        );
      },
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String count,
    required IconData icon,
    required Color bgColor,
    required Color textColor,
    Color? titleColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: textColor, size: 24),
          const SizedBox(height: 24),
          Text(title, style: TextStyle(color: titleColor ?? textColor.withOpacity(0.8), fontSize: 12)),
          const SizedBox(height: 4),
          Text(count, style: TextStyle(color: textColor, fontSize: 28, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildLentItemCard(BuildContext context, LentItem item, ItemProvider provider) {
    final statusColor = item.isReturned
        ? Colors.green
        : item.isOverdue
            ? const Color(0xFFD32F2F)
            : primaryTeal;
    final statusBgColor = item.isReturned
        ? const Color(0xFFE8F5E9)
        : item.isOverdue
            ? const Color(0xFFFFEBEE)
            : const Color(0xFFE0F2F1);
    final statusText = item.isReturned ? 'Dikembalikan' : item.isOverdue ? 'Terlambat' : 'Dipinjam';

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 5,
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.inventory_2, color: Colors.grey, size: 30),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const SizedBox(height: 4),
                                Text('Peminjam: ${item.borrower}', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: statusBgColor, borderRadius: BorderRadius.circular(12)),
                            child: Text(statusText, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Divider(height: 1, color: Colors.grey[200]),
                      const SizedBox(height: 12),
                      if (!item.isReturned) ...[
                        Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                            const SizedBox(width: 6),
                            Text(
                              '${DateFormat('d MMM').format(item.borrowedDate)} — ${DateFormat('d MMM yyyy').format(item.dueDate)}',
                              style: const TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                            const Spacer(),
                            Text(
                              item.isOverdue ? '${item.daysLeft.abs()} hari terlambat' : '${item.daysLeft} hari lagi',
                              style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: item.progressValue,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                            minHeight: 5,
                          ),
                        ),
                      ] else
                        Row(
                          children: [
                            const Icon(Icons.check_circle, size: 14, color: Colors.green),
                            const SizedBox(width: 6),
                            Text('Dikembalikan', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context, int current) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.home, 'Home', current == 0, () {}),
          _buildNavItem(Icons.add_circle_outline, 'Tambah', current == 1, () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const AddItemScreen()));
          }),
          _buildNavItem(Icons.person_outline, 'Profil', current == 2, () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
          }),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: isActive
            ? const EdgeInsets.symmetric(horizontal: 20, vertical: 8)
            : const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: isActive ? BoxDecoration(color: primaryTeal, borderRadius: BorderRadius.circular(20)) : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isActive ? Colors.white : Colors.grey, size: isActive ? 20 : 24),
            if (isActive) const SizedBox(height: 2),
            Text(label, style: TextStyle(
              color: isActive ? Colors.white : Colors.grey,
              fontSize: isActive ? 12 : 11,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            )),
          ],
        ),
      ),
    );
  }
}
