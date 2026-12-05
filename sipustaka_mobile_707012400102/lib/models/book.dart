import '../config/api_config.dart';

// ============================================================
// MODEL BOOK
// ============================================================
// Contoh JSON dari API:
// {
//   "id": 1, "judul": "Laravel Dasar", "penulis": "Budi",
//   "penerbit": "Informatika", "tahun_terbit": 2024, "stok": 5,
//   "cover_name": "sampul.png",                          <- boleh null
//   "cover_url": "http://10.0.2.2:8001/api/books/1/cover", <- boleh null
//   "updated_at": "2026-11-14T10:00:00.000000Z"
// }

class Book {
  final int id;
  final String judul;
  final String penulis;
  final String penerbit;
  final int tahunTerbit;
  final int stok;
  final String? coverName;
  final String? coverUrl;
  final DateTime? updatedAt;

  Book({
    required this.id,
    required this.judul,
    required this.penulis,
    required this.penerbit,
    required this.tahunTerbit,
    required this.stok,
    this.coverName,
    this.coverUrl,
    this.updatedAt,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: int.parse(json['id'].toString()),
      judul: json['judul'] ?? '',
      penulis: json['penulis'] ?? '',
      penerbit: json['penerbit'] ?? '',
      tahunTerbit: int.tryParse(json['tahun_terbit'].toString()) ?? 0,
      stok: int.tryParse(json['stok'].toString()) ?? 0,
      coverName: json['cover_name'],
      coverUrl: json['cover_url'],
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '')?.toLocal(),
    );
  }

  bool get hasCover => coverUrl != null;

  /// URL sampul dibangun dari ApiConfig (server mengirim host 127.0.0.1 yang
  /// tidak terjangkau emulator) + versi agar cache gambar lama tidak dipakai.
  String get imageUrl =>
      '${ApiConfig.baseUrl}/books/$id/cover?v=${updatedAt?.millisecondsSinceEpoch}';
}
