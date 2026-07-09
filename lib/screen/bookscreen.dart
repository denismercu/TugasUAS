import 'package:flutter/material.dart';
import '../model/book.dart';
import '../service/api.dart';
import '../database/database.dart';
import 'detailbook.dart'; // Tambahan agar bisa diklik ke detail

class SearchBookScreen extends StatefulWidget {
  const SearchBookScreen({super.key});

  @override
  State<SearchBookScreen> createState() => _SearchBookScreenState();
}

class _SearchBookScreenState extends State<SearchBookScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Book> _searchResults = [];
  bool _isLoading = false;
  String _selectedFilter = 'all'; // Variabel untuk menyimpan filter aktif

  void _performSearch() async {
    if (_searchController.text.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Mengirimkan nilai filter ke API
      final results = await ApiService.searchBooks(
        _searchController.text, 
        filterType: _selectedFilter
      );
      if (!mounted) return; 
      setState(() {
        _searchResults = results;
      });
    } catch (e) {
      if (!mounted) return; 
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mencari buku: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Fungsi saat tombol filter ditekan
  void _onFilterChanged(String filter) {
    setState(() {
      _selectedFilter = filter;
    });
    // Langsung cari ulang secara otomatis jika kolom teks tidak kosong
    if (_searchController.text.isNotEmpty) {
      _performSearch();
    }
  }

  void _saveBookToDatabase(Book book) async {
    await DatabaseHelper.instance.insertBook(book.toMap());
    
    if (mounted) { 
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Buku "${book.title}" berhasil ditambahkan!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // Desain tombol filter
  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) _onFilterChanged(value);
      },
      selectedColor: Colors.teal,
      backgroundColor: const Color(0xFF1F2937),
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.white70,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Cari Buku'),
        backgroundColor: const Color(0xFF1F2937),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- BAGIAN PENCARIAN ---
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Ketik judul atau penulis...',
                      hintStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: const Color(0xFF1F2937),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => _performSearch(),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _performSearch,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Icon(Icons.search, color: Colors.white),
                ),
              ],
            ),
            
            // --- TAMBAHAN: ROW FILTER CHIPS ---
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Semua Buku', 'all'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Gratis (Bisa Dibaca)', 'free'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Berbayar', 'paid'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // --- BAGIAN HASIL PENCARIAN ---
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Colors.teal))
                  : _searchResults.isEmpty
                      ? const Center(
                          child: Text(
                            'Belum ada hasil pencarian.',
                            style: TextStyle(color: Colors.white54),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _searchResults.length,
                          itemBuilder: (context, index) {
                            final book = _searchResults[index];
                            return Card(
                              color: const Color(0xFF1F2937),
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: ListTile(
                                onTap: () {
                                  // Navigasi ke halaman detail agar bisa di preview
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => BookDetailScreen(book: book)),
                                  );
                                },
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: book.thumbnailUrl.isNotEmpty
                                      ? Image.network(book.thumbnailUrl, width: 50, height: 70, fit: BoxFit.cover)
                                      : Container(width: 50, height: 70, color: Colors.grey[800], child: const Icon(Icons.book)),
                                ),
                                title: Text(
                                  book.title, 
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                // Tambahan: Menampilkan Status Harga di Hasil Pencarian
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(book.author, style: const TextStyle(color: Colors.white70), maxLines: 1),
                                    const SizedBox(height: 4),
                                    Text(
                                      book.price, 
                                      style: TextStyle(
                                        color: book.isFree ? Colors.greenAccent : Colors.orangeAccent,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      )
                                    ),
                                  ],
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.bookmark_add, color: Colors.teal),
                                  onPressed: () => _saveBookToDatabase(book),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}