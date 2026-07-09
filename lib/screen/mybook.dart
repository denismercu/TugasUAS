import 'package:flutter/material.dart';
import '../database/database.dart'; 

class MyBooksScreen extends StatefulWidget {
  const MyBooksScreen({super.key}); 

  @override
  State<MyBooksScreen> createState() => _MyBooksScreenState();
}

class _MyBooksScreenState extends State<MyBooksScreen> {
  List<Map<String, dynamic>> _myBooks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.instance.getAllBooks();
    setState(() {
      _myBooks = data;
      _isLoading = false;
    });
  }

  void _showActionSheet(Map<String, dynamic> book) {
    String currentStatus = book['status'] ?? 'Belum dibaca';
    double currentRating = (book['rating'] as num?)?.toDouble() ?? 0.0;
    int bookId = book['id'];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white, // Latar belakang menu bawah menjadi putih
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)), // Lengkungan lebih halus
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book['title'] ?? 'Tanpa Judul', 
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))
                  ),
                  const SizedBox(height: 24),
                  
                  const Text('Status Bacaan:', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: DropdownButton<String>(
                      value: currentStatus,
                      isExpanded: true,
                      underline: const SizedBox(), // Menghilangkan garis bawah bawaan dropdown
                      dropdownColor: Colors.white,
                      style: const TextStyle(color: Color(0xFF1E293B), fontSize: 16, fontWeight: FontWeight.w500),
                      items: <String>['Belum dibaca', 'Sedang dibaca', 'Selesai dibaca']
                          .map((String value) => DropdownMenuItem<String>(value: value, child: Text(value)))
                          .toList(),
                      onChanged: (String? newValue) => setModalState(() => currentStatus = newValue!),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Rating Pribadi:', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w600)),
                      Text(currentRating.toStringAsFixed(1), style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 20)),
                    ],
                  ),
                  Slider(
                    value: currentRating,
                    min: 0, max: 5, divisions: 10,
                    activeColor: Colors.orange,
                    inactiveColor: Colors.orange.withValues(alpha: 0.2),
                    onChanged: (value) => setModalState(() => currentRating = value),
                  ),
                  const SizedBox(height: 32),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            bool? confirm = await showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                backgroundColor: Colors.white,
                                title: const Text('Hapus Buku', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold)),
                                content: const Text('Yakin ingin menghapus buku ini dari koleksi?', style: TextStyle(color: Colors.black87)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal', style: TextStyle(color: Colors.black54))),
                                  TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold))),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              await DatabaseHelper.instance.deleteBook(bookId);
                              if (!mounted) return;
                              Navigator.pop(context);
                              _loadBooks();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Buku dihapus'), backgroundColor: Colors.black87)
                              );
                            }
                          },
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                          label: const Text('Hapus', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: Colors.redAccent),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            await DatabaseHelper.instance.updateBook(bookId, {
                              'id': bookId,
                              'status': currentStatus,
                              'rating': currentRating,
                            });
                            if (!mounted) return;
                            Navigator.pop(context);
                            _loadBooks();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Perubahan disimpan!'), backgroundColor: Colors.teal)
                            );
                          },
                          icon: const Icon(Icons.save),
                          label: const Text('Simpan', style: TextStyle(fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 4,
                            shadowColor: Colors.teal.withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Warna latar belakang keabuan terang
      appBar: AppBar(
        title: const Text('Koleksi Saya', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : _myBooks.isEmpty
              ? const Center(child: Text('Koleksimu kosong.', style: TextStyle(color: Colors.black54, fontSize: 16)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _myBooks.length,
                  itemBuilder: (context, index) {
                    final book = _myBooks[index];
                    Color statusColor = Colors.purple;
                    if (book['status'] == 'Sedang dibaca') statusColor = Colors.orange;
                    if (book['status'] == 'Selesai dibaca') statusColor = Colors.green;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: book['thumbnailUrl'] != null && book['thumbnailUrl'].isNotEmpty
                              ? Image.network(book['thumbnailUrl'], width: 60, height: 90, fit: BoxFit.cover)
                              : Container(
                                  width: 60, height: 90, color: Colors.grey.shade200,
                                  child: Icon(Icons.book, size: 30, color: Colors.grey.shade400),
                                ),
                        ),
                        title: Text(
                          book['title'] ?? 'Tanpa Judul', 
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B), fontSize: 15),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(book['author'] ?? '-', style: const TextStyle(color: Colors.black54, fontSize: 13)),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.1), // Warna latar belakang lencana yang tipis
                                  border: Border.all(color: statusColor.withValues(alpha: 0.5)), 
                                  borderRadius: BorderRadius.circular(6)
                                ),
                                child: Text(
                                  book['status'] ?? 'Belum dibaca', 
                                  style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold)
                                ),
                              ),
                            ],
                          ),
                        ),
                        trailing: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.edit_note_rounded, color: Colors.teal, size: 28),
                          ],
                        ),
                        onTap: () => _showActionSheet(book), 
                      ),
                    );
                  },
                ),
    );
  }
}