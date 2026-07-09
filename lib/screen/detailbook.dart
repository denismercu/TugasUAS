import 'package:flutter/material.dart';
import '../model/book.dart';
import '../database/database.dart';
import 'readbook.dart'; 

class BookDetailScreen extends StatefulWidget {
  final Book book;
  const BookDetailScreen({super.key, required this.book});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  Book? _savedBook; 
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkIfBookSaved();
  }

  Future<void> _checkIfBookSaved() async {
    final bookInDb = await DatabaseHelper.instance.getBookByApiId(widget.book.apiId);
    setState(() {
      _savedBook = bookInDb;
      _isLoading = false;
    });
  }

  Future<void> _saveToCollection() async {
    await DatabaseHelper.instance.insertBook(widget.book.toMap());
    _checkIfBookSaved(); 
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Berhasil ditambahkan ke koleksi!'), backgroundColor: Colors.green),
      );
    }
  }

  void _openReader() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReadBookScreen(book: _savedBook!),
      ),
    ).then((_) => _checkIfBookSaved()); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Detail Buku'),
        backgroundColor: const Color(0xFF1F2937),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.teal))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch, 
              children: [
                Center(
                  child: Hero(
                    tag: widget.book.apiId,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: widget.book.thumbnailUrl.isNotEmpty
                          ? Image.network(widget.book.thumbnailUrl, height: 300, fit: BoxFit.cover)
                          : Container(
                              height: 300, 
                              width: 200, 
                              color: Colors.grey[800], 
                              child: const Icon(Icons.book, size: 100, color: Colors.white24)
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                
                Text(
                  widget.book.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  'Oleh: ${widget.book.author}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.blueAccent),
                ),
                
                const SizedBox(height: 12),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: widget.book.isFree ? Colors.green.withValues(alpha: 0.2) : Colors.orange.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: widget.book.isFree ? Colors.green : Colors.orange),
                    ),
                    child: Text(
                      widget.book.price,
                      style: TextStyle(
                        fontSize: 16, 
                        fontWeight: FontWeight.bold, 
                        color: widget.book.isFree ? Colors.greenAccent : Colors.orangeAccent
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 30),

                // --- LOGIKA TOMBOL YANG SUDAH DIBERSIHKAN ---
                SizedBox(
                  height: 55,
                  child: _savedBook != null
                      ? ElevatedButton.icon(
                          onPressed: () {
                            if (_savedBook!.webReaderLink.isNotEmpty) {
                              _openReader(); 
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Maaf, versi digital buku ini belum tersedia dari Google.'), 
                                  backgroundColor: Colors.red
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.menu_book),
                          label: const Text('Lanjutkan Membaca', style: TextStyle(fontSize: 16)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orangeAccent,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        )
                      : ElevatedButton.icon(
                          onPressed: _saveToCollection,
                          icon: const Icon(Icons.bookmark_add),
                          label: const Text('Tambahkan ke Koleksi', style: TextStyle(fontSize: 16)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                ),
              ],
            ),
          ),
    );
  }
}