import '../models/product.dart';

// ============================================================
// STATE PRODUK
// ============================================================

class ProductState {
  final List<Product> products; // daftar produk
  final bool isLoading; // sedang mengambil daftar produk
  final bool isSaving; // sedang tambah / ubah / hapus produk
  final String? errorText; // error saat memuat daftar (tampil di layar)
  final String? message; // pesan untuk SnackBar
  final bool isError; // true = pesan error (merah)

  const ProductState({
    this.products = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.errorText,
    this.message,
    this.isError = false,
  });
}
