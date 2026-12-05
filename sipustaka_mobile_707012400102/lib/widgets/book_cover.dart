import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/book.dart';

/// Sampul buku 2:3. Memakai gambar dari GET /api/books/{id}/cover;
/// tanpa gambar (atau gagal dimuat) tampil sampul tipografis.
/// [width] kosong berarti mengisi lebar induknya.
class BookCover extends StatelessWidget {
  final Book book;
  final double? width;

  const BookCover({super.key, required this.book, this.width});

  @override
  Widget build(BuildContext context) {
    final cover = AspectRatio(
      aspectRatio: 2 / 3,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: AppColors.line),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(1),
          child: book.hasCover
              ? Image.network(
                  book.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _TypeCover(book: book),
                )
              : _TypeCover(book: book),
        ),
      ),
    );

    return width == null ? cover : SizedBox(width: width, child: cover);
  }
}

class _TypeCover extends StatelessWidget {
  final Book book;

  const _TypeCover({required this.book});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.coverColors[book.id % AppColors.coverColors.length];

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final small = w < 80;

        return Container(
          color: color,
          padding: EdgeInsets.all(small ? 4 : w * 0.09),
          alignment: small ? Alignment.center : Alignment.topLeft,
          child: small
              ? Text(
                  book.judul.isEmpty ? '?' : book.judul[0].toUpperCase(),
                  style: const TextStyle(
                    fontFamily: AppFonts.serif,
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        book.judul,
                        overflow: TextOverflow.fade,
                        style: TextStyle(
                          fontFamily: AppFonts.serif,
                          color: Colors.white,
                          fontSize: (w / 8).clamp(11.0, 26.0),
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                        ),
                      ),
                    ),
                    Text(
                      book.penulis,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppFonts.mono,
                        color: Colors.white70,
                        fontSize: (w / 14).clamp(9.0, 13.0),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}
