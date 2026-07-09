class Book {
  final int? id;
  final String apiId;
  final String title;
  final String author;
  final String thumbnailUrl;
  final String status;
  final double rating;
  final int pageCount;
  int currentPage;
  final bool isFree;
  final String price;
  final String webReaderLink;

  Book({
    this.id,
    required this.apiId,
    required this.title,
    required this.author,
    required this.thumbnailUrl,
    this.status = 'Belum dibaca', // Default ini akan ditimpa oleh fromJson
    this.rating = 0.0,
    this.pageCount = 100,
    this.currentPage = 1,
    required this.isFree,
    required this.price,
    required this.webReaderLink,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'api_id': apiId,
      'title': title,
      'author': author,
      'thumbnailUrl': thumbnailUrl,
      'status': status, // Akan menyimpan status pintar ke SQLite
      'rating': rating,
      'pageCount': pageCount,
      'currentPage': currentPage,
      'isFree': isFree ? 1 : 0,
      'price': price,
      'webReaderLink': webReaderLink,
    };
  }

  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'],
      apiId: map['api_id'] ?? '',
      title: map['title'] ?? 'Tanpa Judul',
      author: map['author'] ?? 'Tidak Diketahui',
      thumbnailUrl: map['thumbnailUrl'] ?? '',
      status: map['status'] ?? 'Belum dibaca',
      rating: (map['rating'] ?? 0.0).toDouble(),
      pageCount: map['pageCount'] ?? 100,
      currentPage: map['currentPage'] ?? 1,
      isFree: map['isFree'] == 1,
      price: map['price'] ?? 'Tidak Diketahui',
      webReaderLink: map['webReaderLink'] ?? '',
    );
  }

  factory Book.fromJson(Map<String, dynamic> json) {
    final volumeInfo = json['volumeInfo'] ?? {};
    final saleInfo = json['saleInfo'] ?? {};
    final accessInfo = json['accessInfo'] ?? {};

    // 1. Cek apakah buku gratis
    final bool free = saleInfo['saleability'] == 'FREE';
    
    // 2. Format teks harga
    String priceText = 'Tidak Diketahui';
    if (free) {
      priceText = 'Gratis';
    } else if (saleInfo['saleability'] == 'FOR_SALE') {
      final amount = saleInfo['listPrice']?['amount'];
      final currency = saleInfo['listPrice']?['currencyCode'];
      priceText = amount != null ? '$currency $amount' : 'Berbayar';
    } else {
      priceText = 'Tidak Dijual Digital';
    }

    // 3. LOGIKA PINTAR WISHLIST
    // Jika gratis -> Belum dibaca. Jika berbayar -> Wishlist.
    String initialStatus = free ? 'Belum dibaca' : 'Wishlist';

    return Book(
      apiId: json['id'] ?? '',
      title: volumeInfo['title'] ?? 'Tanpa Judul',
      author: (volumeInfo['authors'] as List?)?.join(', ') ?? 'Tidak Diketahui',
      thumbnailUrl: volumeInfo['imageLinks']?['thumbnail'] ?? '',
      pageCount: volumeInfo['pageCount'] ?? 100,
      currentPage: 1,
      isFree: free,
      price: priceText,
      webReaderLink: accessInfo['webReaderLink'] ?? '',
      status: initialStatus, // Tanamkan status otomatis di sini
    );
  }
}