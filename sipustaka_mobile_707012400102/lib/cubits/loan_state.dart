import '../models/loan.dart';

// ============================================================
// STATE PEMINJAMAN
// ============================================================

class LoanState {
  final List<Loan> loans; // peminjaman milik user yang login
  final bool isLoading; // sedang mengambil daftar peminjaman
  final bool isSaving; // sedang pinjam / kembalikan / hapus
  final String? errorText; // error saat memuat daftar (tampil di layar)
  final String? message; // pesan untuk SnackBar
  final bool isError; // true = pesan error (merah)

  const LoanState({
    this.loans = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.errorText,
    this.message,
    this.isError = false,
  });
}
