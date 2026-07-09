import 'package:flutter/material.dart';
import 'dashboard.dart'; // Pastikan nama file halaman utama pencarian bukumu benar (misal: bookscreen.dart)
import 'mybook.dart';     // Halaman Koleksi 
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const DashboardScreen(), // Ganti dengan nama Class dari halaman pencarianmu (misal BookScreen atau SearchBookScreen)
    const MyBooksScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white, // Ubah warna latar menjadi putih
        selectedItemColor: Colors.teal, // Ikon aktif tetap hijau toska
        unselectedItemColor: Colors.grey.shade400, // Ikon pasif abu-abu lembut
        elevation: 8,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Cari Buku',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book),
            label: 'Koleksiku',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}