import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/book.dart';
import 'book_cover.dart';

/// Satu buku di grid halaman utama: sampul, judul, penulis, stok.
class BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;

  const BookCard({super.key, required this.book, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final inStock = book.stok > 0;

    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BookCover(book: book),
          const SizedBox(height: 10),
          Text(
            book.judul,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: AppFonts.serif,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.2,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            book.penulis,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
          const SizedBox(height: 4),
          Text(
            inStock ? 'stok ${book.stok}' : 'stok habis',
            style: TextStyle(
              fontFamily: AppFonts.mono,
              fontSize: 12,
              color: inStock ? AppColors.textDark : AppColors.danger,
            ),
          ),
        ],
      ),
    );
  }
}
