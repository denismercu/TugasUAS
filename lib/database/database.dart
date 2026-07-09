import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../model/book.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('books.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    // 1. Tabel Buku (Sudah ditambahkan fitur WebView dan Harga)
    await db.execute('''
      CREATE TABLE books (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        api_id TEXT,
        title TEXT,
        author TEXT,
        thumbnailUrl TEXT,
        status TEXT,
        rating REAL,
        pageCount INTEGER,
        currentPage INTEGER,
        isFree INTEGER,
        price TEXT,
        webReaderLink TEXT
      )
    ''');

    // 2. Tabel Akun (Untuk Login Dashboard)
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    // 3. Masukkan akun bawaan
    await db.insert('users', {
      'username': 'mercu',
      'password': '1234',
    });
  }

  // ==========================================
  // FUNGSI CRUD BUKU (CREATE, READ, UPDATE, DELETE)
  // ==========================================

  // Menyimpan buku ke koleksi
  Future<int> insertBook(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('books', row);
  }

  // Mengambil seluruh buku untuk ditampilkan di koleksi
  Future<List<Map<String, dynamic>>> getAllBooks() async {
    final db = await instance.database;
    return await db.query('books');
  }

  // Mengecek apakah buku spesifik sudah ada di database (untuk ubah tombol)
  Future<Book?> getBookByApiId(String apiId) async {
    final db = await instance.database;
    final maps = await db.query(
      'books',
      where: 'api_id = ?',
      whereArgs: [apiId],
    );
    if (maps.isNotEmpty) {
      return Book.fromMap(maps.first);
    }
    return null;
  }

  // Memperbarui buku (Digunakan di mybook.dart untuk ubah status/rating)
  Future<int> updateBook(int id, Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.update(
      'books',
      row,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Menghapus buku (Digunakan di mybook.dart untuk fitur hapus)
  Future<int> deleteBook(int id) async {
    final db = await instance.database;
    return await db.delete(
      'books',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Memperbarui progres bacaan (Digunakan untuk Mock Reader)
  Future<int> updateReadingProgress(String apiId, int page) async {
    final db = await instance.database;
    return await db.update(
      'books',
      {'currentPage': page, 'status': 'Sedang dibaca'},
      where: 'api_id = ?',
      whereArgs: [apiId],
    );
  }

  // ==========================================
  // FUNGSI STATISTIK & AKUN
  // ==========================================

  // Mengambil angka statistik untuk Dashboard
  Future<Map<String, int>> getDashboardStats() async {
    final db = await instance.database;
    
    final total = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM books')) ?? 0;
    final selesai = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM books WHERE status = "Selesai"')) ?? 0;
    final sedang = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM books WHERE status = "Sedang dibaca"')) ?? 0;
    final wishlist = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM books WHERE status = "Wishlist"')) ?? 0;

    return {
      'total': total,
      'selesai': selesai,
      'sedang': sedang,
      'wishlist': wishlist,
    };
  }

  // Validasi Login
  Future<bool> login(String username, String password) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    return result.isNotEmpty; 
  }
}