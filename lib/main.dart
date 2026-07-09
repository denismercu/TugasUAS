import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart'; 

// Pastikan lokasi import ini sesuai dengan struktur folder kamu
import 'screen/login_screen.dart'; 
import 'screen/home_screen.dart';  

void main() async {
  // Wajib ditambahkan sebelum inisialisasi Firebase
  WidgetsFlutterBinding.ensureInitialized();
  
  // Menyalakan mesin Firebase sesuai platform
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Book App',
      debugShowCheckedModeBanner: false, // Menghilangkan tulisan pita "DEBUG" di kanan atas
      theme: ThemeData(
        primarySwatch: Colors.teal,
        brightness: Brightness.light, // Mengubah dari dark menjadi light
        scaffoldBackgroundColor: const Color(0xFFF8FAFC), // Warna latar terang keabuan
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF1E293B), // Warna teks AppBar menjadi gelap
          elevation: 0, // Menghilangkan bayangan kaku di bawah AppBar
        ),
      ),
      // --- SISTEM SATPAM FIREBASE ---
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // 1. Jika aplikasi masih memuat/mengecek status login
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              backgroundColor: Color(0xFF121212),
              body: Center(child: CircularProgressIndicator(color: Colors.teal)),
            );
          }
          
          // 2. Jika user terdeteksi SUDAH LOGIN sebelumnya
          if (snapshot.hasData) {
            // Maka langsung arahkan ke HomeScreen (yang ada navigasi bawah)
            return const HomeScreen(); 
          }
          
          // 3. Jika user BELUM LOGIN atau baru saja LOGOUT
          // Maka paksa arahkan ke Halaman Login/Register
          return const LoginScreen();
        },
      ),
    );
  }
}