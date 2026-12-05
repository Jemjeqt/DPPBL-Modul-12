import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/product.dart';
import '../models/upload_file.dart';
import '../services/api_service.dart';
import 'product_state.dart';

// ============================================================
// PRODUCT CUBIT (CRUD PRODUK)
// ============================================================
// Pola setiap fungsi selalu sama:
//   1. emit state "loading"
//   2. panggil API (di dalam try)
//   3. berhasil -> emit state dengan data baru
//      gagal    -> emit state dengan pesan error (catch)

class ProductCubit extends Cubit<ProductState> {
  final ApiService api;

  ProductCubit(this.api) : super(const ProductState());

  /// READ: ambil semua produk (GET /products), boleh dengan kata kunci
  Future<void> loadProducts({String search = ''}) async {
    emit(ProductState(products: state.products, isLoading: true));
    try {
      final products = await api.getProducts(search: search);
      emit(ProductState(products: products));
    } on ApiException catch (e) {
      emit(ProductState(products: state.products, errorText: e.message));
    }
  }

  /// READ: ambil satu produk lengkap dengan ulasannya (GET /products/{id})
  Future<void> loadProductDetail(int id) async {
    try {
      final product = await api.getProduct(id);
      emit(ProductState(products: _replaceProduct(product)));
    } on ApiException catch (e) {
      emit(
        ProductState(products: state.products, message: e.message, isError: true),
      );
    }
  }

  /// CREATE: tambah produk (POST /products). Mengembalikan true jika berhasil.
  Future<bool> createProduct(
    Map<String, String> fields, {
    UploadFile? image,
  }) async {
    emit(ProductState(products: state.products, isSaving: true));
    try {
      final created = await api.createProduct(fields, image: image);
      // Respons POST belum memuat data penjual, jadi ambil ulang produk lengkap
      final product = await api.getProduct(created.id);
      emit(
        ProductState(
          products: [product, ...state.products],
          message: 'Produk berhasil ditambahkan',
        ),
      );
      return true;
    } on ApiException catch (e) {
      emit(
        ProductState(products: state.products, message: e.message, isError: true),
      );
      return false;
    }
  }

  /// UPDATE: ubah produk (PATCH /products/{id}). Mengembalikan true jika berhasil.
  Future<bool> updateProduct(
    int id,
    Map<String, String> fields, {
    UploadFile? image,
    bool removeImage = false,
  }) async {
    emit(ProductState(products: state.products, isSaving: true));
    try {
      await api.updateProduct(
        id,
        fields,
        image: image,
        removeImage: removeImage,
      );
      final product = await api.getProduct(id);
      emit(
        ProductState(
          products: _replaceProduct(product),
          message: 'Produk berhasil diubah',
        ),
      );
      return true;
    } on ApiException catch (e) {
      emit(
        ProductState(products: state.products, message: e.message, isError: true),
      );
      return false;
    }
  }

  /// DELETE: hapus produk (DELETE /products/{id}). Mengembalikan true jika berhasil.
  Future<bool> deleteProduct(int id) async {
    emit(ProductState(products: state.products, isSaving: true));
    try {
      await api.deleteProduct(id);
      emit(
        ProductState(
          products: state.products.where((p) => p.id != id).toList(),
          message: 'Produk berhasil dihapus',
        ),
      );
      return true;
    } on ApiException catch (e) {
      emit(
        ProductState(products: state.products, message: e.message, isError: true),
      );
      return false;
    }
  }

  /// Mengganti satu produk di dalam daftar dengan versi terbarunya.
  List<Product> _replaceProduct(Product newProduct) {
    return state.products
        .map((p) => p.id == newProduct.id ? newProduct : p)
        .toList();
  }
}
