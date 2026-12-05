import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/book.dart';
import '../models/upload_file.dart';
import '../services/api_service.dart';
import 'book_state.dart';

// ============================================================
// BOOK CUBIT (CRUD BUKU)
// ============================================================
// Pola setiap fungsi selalu sama:
//   1. emit state "loading"
//   2. panggil API (di dalam try)
//   3. berhasil -> emit state dengan data baru
//      gagal    -> emit state dengan pesan error (catch)

class BookCubit extends Cubit<BookState> {
  final ApiService api;

  BookCubit(this.api) : super(const BookState());

  /// READ: ambil semua buku (GET /books)
  Future<void> loadBooks() async {
    emit(BookState(books: state.books, isLoading: true));
    try {
      final books = await api.getBooks();
      emit(BookState(books: books));
    } on ApiException catch (e) {
      emit(BookState(books: state.books, errorText: e.message));
    }
  }

  /// READ: ambil satu buku terbaru (GET /books/{id}), misalnya untuk stok
  Future<void> loadBookDetail(int id) async {
    try {
      final book = await api.getBook(id);
      emit(BookState(books: _replaceBook(book)));
    } on ApiException catch (e) {
      emit(BookState(books: state.books, message: e.message, isError: true));
    }
  }

  /// CREATE: tambah buku (POST /books). Mengembalikan true jika berhasil.
  Future<bool> createBook(
    Map<String, String> fields, {
    UploadFile? cover,
  }) async {
    emit(BookState(books: state.books, isSaving: true));
    try {
      final book = await api.createBook(fields, cover: cover);
      emit(
        BookState(
          books: [book, ...state.books],
          message: 'Buku berhasil ditambahkan',
        ),
      );
      return true;
    } on ApiException catch (e) {
      emit(BookState(books: state.books, message: e.message, isError: true));
      return false;
    }
  }

  /// UPDATE: ubah buku (PATCH /books/{id}). Mengembalikan true jika berhasil.
  Future<bool> updateBook(
    int id,
    Map<String, String> fields, {
    UploadFile? cover,
    bool removeCover = false,
  }) async {
    emit(BookState(books: state.books, isSaving: true));
    try {
      final book = await api.updateBook(
        id,
        fields,
        cover: cover,
        removeCover: removeCover,
      );
      emit(
        BookState(books: _replaceBook(book), message: 'Buku berhasil diubah'),
      );
      return true;
    } on ApiException catch (e) {
      emit(BookState(books: state.books, message: e.message, isError: true));
      return false;
    }
  }

  /// DELETE: hapus buku (DELETE /books/{id}). Mengembalikan true jika berhasil.
  Future<bool> deleteBook(int id) async {
    emit(BookState(books: state.books, isSaving: true));
    try {
      await api.deleteBook(id);
      emit(
        BookState(
          books: state.books.where((b) => b.id != id).toList(),
          message: 'Buku berhasil dihapus',
        ),
      );
      return true;
    } on ApiException catch (e) {
      emit(BookState(books: state.books, message: e.message, isError: true));
      return false;
    }
  }

  /// Mengganti satu buku di dalam daftar dengan versi terbarunya.
  List<Book> _replaceBook(Book newBook) {
    return state.books.map((b) => b.id == newBook.id ? newBook : b).toList();
  }
}
