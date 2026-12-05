import 'book.dart';

// ============================================================
// MODEL LOAN (PEMINJAMAN)
// ============================================================
// Contoh JSON dari API (tabel loans, beserta relasi book):
// {
//   "id": 1, "book_id": 3, "user_id": 2,
//   "tanggal_pinjam": "2026-11-14",
//   "tanggal_kembali": null,            <- boleh null
//   "status": "Dipinjam",
//   "book": { ...data buku... }
// }

class Loan {
  static const statusDipinjam = 'Dipinjam';
  static const statusDikembalikan = 'Dikembalikan';

  final int id;
  final int bookId;
  final int userId;
  final DateTime? tanggalPinjam;
  final DateTime? tanggalKembali;
  final String status;
  final Book? book;

  Loan({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.status,
    this.tanggalPinjam,
    this.tanggalKembali,
    this.book,
  });

  factory Loan.fromJson(Map<String, dynamic> json) {
    return Loan(
      id: int.parse(json['id'].toString()),
      bookId: int.parse(json['book_id'].toString()),
      userId: int.parse(json['user_id'].toString()),
      tanggalPinjam: DateTime.tryParse(json['tanggal_pinjam'] ?? ''),
      tanggalKembali: DateTime.tryParse(json['tanggal_kembali'] ?? ''),
      status: json['status'] ?? statusDipinjam,
      book: json['book'] is Map<String, dynamic>
          ? Book.fromJson(json['book'])
          : null,
    );
  }

  bool get isReturned => status == statusDikembalikan;
}
