import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; 
import '../model/book.dart';
import '../database/database.dart'; 

class ReadBookScreen extends StatefulWidget {
  final Book book;

  const ReadBookScreen({super.key, required this.book});

  @override
  State<ReadBookScreen> createState() => _ReadBookScreenState();
}

// PERBAIKAN TYPO ADA DI BARIS INI:
class _ReadBookScreenState extends State<ReadBookScreen> {
  
  @override
  void initState() {
    super.initState();
    _launchBook(); 
  }

  Future<void> _launchBook() async {
    try {
      // Beritahu SQLite bahwa buku ini "Sedang dibaca"
      await DatabaseHelper.instance.updateReadingProgress(
        widget.book.apiId, 
        widget.book.currentPage
      );
    } catch (e) {
      debugPrint('Gagal memperbarui status membaca: $e');
    }

    // Proses penyesuaian URL keamanan Android
    String urlString = widget.book.webReaderLink;
    if (urlString.startsWith('http://')) {
      urlString = urlString.replaceFirst('http://', 'https://');
    }

    final Uri url = Uri.parse(urlString);
    
    try {
      final bool launched = await launchUrl(
        url,
        mode: LaunchMode.externalApplication, 
      );

      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal membuka browser bawaan HP.'), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Link tidak valid atau diblokir HP.'), backgroundColor: Colors.red),
        );
      }
    }
    
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF121212),
      body: Center(
        child: CircularProgressIndicator(color: Colors.teal),
      ),
    );
  }
}