import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/api_service.dart';
import 'review_state.dart';

// ============================================================
// REVIEW CUBIT (CRUD ULASAN)
// ============================================================
// Ulasan berelasi dengan produk lewat product_id.

class ReviewCubit extends Cubit<ReviewState> {
  final ApiService api;

  ReviewCubit(this.api) : super(const ReviewState());

  /// READ: ambil semua ulasan (GET /reviews)
  Future<void> loadReviews() async {
    emit(ReviewState(reviews: state.reviews, isLoading: true));
    try {
      final reviews = await api.getReviews();
      emit(ReviewState(reviews: reviews));
    } on ApiException catch (e) {
      emit(ReviewState(reviews: state.reviews, errorText: e.message));
    }
  }

  /// CREATE: tulis ulasan (POST /reviews). Mengembalikan true jika berhasil.
  Future<bool> createReview(int productId, int rating, String comment) async {
    emit(ReviewState(reviews: state.reviews, isSaving: true));
    try {
      final review = await api.createReview(productId, rating, comment);
      emit(
        ReviewState(
          reviews: [review, ...state.reviews],
          message: 'Ulasan berhasil ditambahkan',
        ),
      );
      return true;
    } on ApiException catch (e) {
      emit(
        ReviewState(reviews: state.reviews, message: e.message, isError: true),
      );
      return false;
    }
  }

  /// UPDATE: ubah ulasan (PATCH /reviews/{id}). Mengembalikan true jika berhasil.
  Future<bool> updateReview(int id, int rating, String comment) async {
    emit(ReviewState(reviews: state.reviews, isSaving: true));
    try {
      final review = await api.updateReview(id, rating, comment);
      emit(
        ReviewState(
          reviews: state.reviews.map((r) => r.id == id ? review : r).toList(),
          message: 'Ulasan berhasil diubah',
        ),
      );
      return true;
    } on ApiException catch (e) {
      emit(
        ReviewState(reviews: state.reviews, message: e.message, isError: true),
      );
      return false;
    }
  }

  /// DELETE: hapus ulasan (DELETE /reviews/{id}). Mengembalikan true jika berhasil.
  Future<bool> deleteReview(int id) async {
    emit(ReviewState(reviews: state.reviews, isSaving: true));
    try {
      await api.deleteReview(id);
      emit(
        ReviewState(
          reviews: state.reviews.where((r) => r.id != id).toList(),
          message: 'Ulasan berhasil dihapus',
        ),
      );
      return true;
    } on ApiException catch (e) {
      emit(
        ReviewState(reviews: state.reviews, message: e.message, isError: true),
      );
      return false;
    }
  }
}
