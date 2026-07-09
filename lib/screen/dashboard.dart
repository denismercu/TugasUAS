import 'package:flutter/material.dart';
import '../model/book.dart';
import '../service/api.dart';
import '../database/database.dart';
import 'bookscreen.dart'; 
import 'detailbook.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, int> _stats = {
    'total': 0,
    'selesai': 0,
    'sedang': 0,
    'wishlist': 0,
  };

  late Future<List<Book>> _myBooksFuture;

  @override
  void initState() {
    super.initState();
    _refreshData(); 
  }

  void _refreshData() {
    _loadStats();
    setState(() {
      _myBooksFuture = DatabaseHelper.instance.getAllBooks().then(
        (dataMentah) => dataMentah.map((item) => Book.fromMap(item)).toList()
      );
    });
  }

  Future<void> _loadStats() async {
    final dataMentah = await DatabaseHelper.instance.getAllBooks();
    
    int hitungTotal = dataMentah.length;
    int hitungSelesai = 0;
    int hitungSedang = 0;
    int hitungWishlist = 0;

    for (var item in dataMentah) {
      String statusText = (item['reading_status'] ?? item['status'] ?? '').toString().toLowerCase();
      
      if (statusText.contains('selesai')) {
        hitungSelesai++;
      } else if (statusText.contains('sedang')) {
        hitungSedang++;
      } else if (statusText.contains('wishlist')) {
        hitungWishlist++;
      }
    }

    if (mounted) {
      setState(() {
        _stats = {
          'total': hitungTotal,
          'selesai': hitungSelesai,
          'sedang': hitungSedang,
          'wishlist': hitungWishlist,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Warna untuk teks utama dan sub-teks
    const textColor = Color(0xFF1E293B);
    const subTextColor = Colors.black54;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('BookApp', style: TextStyle(fontWeight: FontWeight.bold)),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0), // Padding sedikit dilebarkan
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Did You Know?',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: textColor)),
              const SizedBox(height: 4),
              const Text('Read 1 page a day keeps the doctor away',
                  style: TextStyle(fontSize: 16, color: Colors.teal)), // Warna aksen toska
              const SizedBox(height: 32),

              const Text('Ringkasan Koleksi',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatItem('Dimiliki', _stats['total'].toString(), Colors.teal),
                  _buildStatItem('Selesai', _stats['selesai'].toString(), Colors.green),
                  _buildStatItem('Dibaca', _stats['sedang'].toString(), Colors.orange),
                  _buildStatItem('Wishlist', _stats['wishlist'].toString(), Colors.purple),
                ],
              ),
              
              const SizedBox(height: 36),

              const Text('Koleksi Saya', 
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
              const SizedBox(height: 16),
              _buildMyCollectionRow(), 
              
              const SizedBox(height: 36),
              
              _buildGenreRow('Mobile App Development', 'flutter+programming'),
              const SizedBox(height: 32), 
              _buildGenreRow('Enterprise Architecture', 'enterprise+architecture'),
              const SizedBox(height: 32),
              _buildGenreRow('Database Management', 'database+optimization'),
              
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SearchBookScreen()),
          ).then((_) => _refreshData()); 
        },
        backgroundColor: Colors.teal,
        elevation: 4,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Tambah Buku', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildMyCollectionRow() {
    return SizedBox(
      height: 250,
      child: FutureBuilder<List<Book>>(
        future: _myBooksFuture, 
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.teal));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: const Center(
                child: Text(
                  'Koleksimu masih kosong.\nYuk tambah buku dari rekomendasi di bawah!', 
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54, fontSize: 15),
                ),
              ),
            );
          }

          final myBooks = snapshot.data!;
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: myBooks.length,
            separatorBuilder: (context, index) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              return _buildBookVisualCard(context, myBooks[index]);
            },
          );
        },
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: color)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.black45)),
          ],
        ),
      ),
    );
  }

  Widget _buildBookVisualCard(BuildContext context, Book book) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookDetailScreen(book: book),
          ),
        ).then((_) => _refreshData()); 
      },
      child: Container(
        width: 140,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04), 
              blurRadius: 8, 
              offset: const Offset(0, 4)
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: book.thumbnailUrl.isNotEmpty
                  ? Image.network(
                      book.thumbnailUrl,
                      height: 180,
                      width: 140,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
                    )
                  : _buildPlaceholder(),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1E293B)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: Colors.grey.shade200,
      height: 180,
      width: 140,
      child: Icon(Icons.book, size: 50, color: Colors.grey.shade400),
    );
  }
  
  Widget _buildGenreRow(String title, String keyword) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
        const SizedBox(height: 16),
        SizedBox(
          height: 260, // Ditinggikan sedikit agar bayangan kartu tidak terpotong
          child: FutureBuilder<List<Book>>(
            future: ApiService.fetchDashboardBooks(keyword), 
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Colors.teal));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('Tidak ada buku ditemukan.', style: TextStyle(color: Colors.black54)));
              }

              final apiBooks = snapshot.data!;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(bottom: 12), // Ruang untuk bayangan
                itemCount: apiBooks.length,
                separatorBuilder: (context, index) => const SizedBox(width: 16),
                itemBuilder: (context, index) {
                  return _buildBookVisualCard(context, apiBooks[index]);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}