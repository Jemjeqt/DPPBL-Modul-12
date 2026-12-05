import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/product.dart';

/// Foto produk berbentuk lingkaran. Jika tidak ada gambar atau gagal
/// dimuat, tampil huruf pertama nama produk.
class ProductPhoto extends StatelessWidget {
  final Product product;
  final double size;

  const ProductPhoto({super.key, required this.product, required this.size});

  @override
  Widget build(BuildContext context) {
    final url = product.imageUrl;

    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: url == null
            ? _placeholder()
            : Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _placeholder(),
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return Container(color: AppColors.hijauMuda);
                },
              ),
      ),
    );
  }

  Widget _placeholder() {
    final initial = product.name.isEmpty ? '?' : product.name[0].toUpperCase();
    return Container(
      color: AppColors.hijauMuda,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: size * 0.4,
          fontWeight: FontWeight.w800,
          color: AppColors.hijau,
        ),
      ),
    );
  }
}
