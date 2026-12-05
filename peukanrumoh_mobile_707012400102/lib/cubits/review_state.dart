import '../models/review.dart';

// ============================================================
// STATE ULASAN
// ============================================================

class ReviewState {
  final List<Review> reviews; // semua ulasan
  final bool isLoading; // sedang mengambil daftar ulasan
  final bool isSaving; // sedang tambah / ubah / hapus ulasan
  final String? errorText; // error saat memuat daftar (tampil di layar)
  final String? message; // pesan untuk SnackBar
  final bool isError; // true = pesan error (merah)

  const ReviewState({
    this.reviews = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.errorText,
    this.message,
    this.isError = false,
  });
}
