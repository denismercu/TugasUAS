import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/book.dart';

class ApiService {
  static const String baseUrl = 'https://www.googleapis.com/books/v1/volumes';
  
  static const String apiKey = 'AIzaSyAq_l3iIaH8iIuL86WICXRYMLD_hIiLQtQ'; 

  // --- PERUBAHAN: Menambahkan parameter filterType ---
  static Future<List<Book>> searchBooks(String query, {String filterType = 'all'}) async {
    try {
      // Siapkan URL dasar
      String urlString = '$baseUrl?q=$query&maxResults=10&key=$apiKey';
      
      // Tambahkan filter khusus Google Books API jika diminta
      if (filterType == 'free') {
        urlString += '&filter=free-ebooks';
      } else if (filterType == 'paid') {
        urlString += '&filter=paid-ebooks';
      }

      final url = Uri.parse(urlString);
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['items'] == null) return [];
        
        return (data['items'] as List).map((item) => Book.fromJson(item)).toList();
      } else {
        return []; 
      }
    } catch (e) {
      return []; 
    }
  }

  static Future<List<Book>> fetchDashboardBooks(String keyword) async {
    try {
      final url = Uri.parse('$baseUrl?q=$keyword&maxResults=5&key=$apiKey');
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['items'] == null) return [];
        return (data['items'] as List).map((item) => Book.fromJson(item)).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }
}