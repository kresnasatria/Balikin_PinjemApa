import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/item_model.dart';
import '../services/item_provider.dart';
import 'home_screen.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  static const Color primaryTeal = Color(0xFF0B7B69);
  final _formKey = GlobalKey<FormState>();

  final _itemController = TextEditingController();
  final _borrowerController = TextEditingController();
  final _contactController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _borrowedDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 7));
  String _condition = 'Good';

  Future<void> _pickDate(bool isDue) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isDue ? _dueDate : _borrowedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: primaryTeal)),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        if (isDue) _dueDate = picked;
        else _borrowedDate = picked;
      });
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final item = LentItem(
      id: const Uuid().v4(),
      name: _itemController.text.trim(),
      borrower: _borrowerController.text.trim(),
      borrowerContact: _contactController.text.trim(),
      borrowedDate: _borrowedDate,
      dueDate: _dueDate,
      notes: _notesController.text.trim(),
      condition: _condition,
    );
    context.read<ItemProvider>().addItem(item);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Barang berhasil ditambahkan!'), backgroundColor: primaryTeal),
    );
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F8),
      body: SafeArea(
        child: Form(
          key: _formKey,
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
                    const Text('Pinjem Apa', style: TextStyle(color: primaryTeal, fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 24),

                const Text('Tambah Barang Pinjaman', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text('Isi informasi barang yang dipinjamkan', style: TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 24),

                _buildLabel('Nama Barang *'),
                _buildField(_itemController, 'cth. Kamera, Buku, Drill...', validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
                const SizedBox(height: 16),

                _buildLabel('Nama Peminjam *'),
                _buildField(_borrowerController, 'cth. Budi', validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
                const SizedBox(height: 16),

                _buildLabel('Kontak Peminjam'),
                _buildField(_contactController, 'No HP atau email (opsional)'),
                const SizedBox(height: 16),

                _buildLabel('Kondisi Barang'),
                _buildDropdown(),
                const SizedBox(height: 16),

                // Dates Row
                Row(
                  children: [
                    Expanded(child: _buildDateTile('Tanggal Pinjam', _borrowedDate, false)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildDateTile('Tanggal Kembali', _dueDate, true)),
                  ],
                ),
                const SizedBox(height: 16),

                _buildLabel('Catatan'),
                _buildField(_notesController, 'Informasi tambahan...', maxLines: 3),
                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryTeal,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Simpan Barang', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black87)),
    );
  }

  Widget _buildField(TextEditingController ctrl, String hint, {String? Function(String?)? validator, int maxLines = 1}) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400]),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _buildDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _condition,
          isExpanded: true,
          items: ['Baru', 'Good', 'Fair', 'Used'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: (v) => setState(() => _condition = v!),
        ),
      ),
    );
  }

  Widget _buildDateTile(String label, DateTime date, bool isDue) {
    return GestureDetector(
      onTap: () => _pickDate(isDue),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16, color: primaryTeal),
                const SizedBox(width: 8),
                Text(DateFormat('d MMM yyyy').format(date), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
