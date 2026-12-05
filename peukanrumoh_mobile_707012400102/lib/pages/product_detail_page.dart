import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/product_cubit.dart';
import '../cubits/product_state.dart';
import '../cubits/review_cubit.dart';
import '../models/product.dart';
import '../models/review.dart';
import '../utils/helpers.dart';
import '../widgets/product_photo.dart';
import '../widgets/rating.dart';
import '../widgets/review_sheet.dart';
import 'login_page.dart';
import 'product_form_page.dart';

// ============================================================
// DETAIL PRODUK + ULASAN  (GET /api/peukanrumoh/products/{id})
// ============================================================
// Ulasan ikut dikirim di dalam respons produk (relasi reviews).

class ProductDetailPage extends StatefulWidget {
  final int productId;

  const ProductDetailPage({super.key, required this.productId});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<ProductCubit>().loadProductDetail(widget.productId);
  }

  void _reload() => context.read<ProductCubit>().loadProductDetail(
    widget.productId,
  );

  Future<void> _writeReview() async {
    if (!context.read<AuthCubit>().state.isLoggedIn) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
      return;
    }
    final saved = await showReviewSheet(context, productId: widget.productId);
    if (saved && mounted) _reload();
  }

  Future<void> _editReview(Review review) async {
    final saved = await showReviewSheet(
      context,
      productId: widget.productId,
      review: review,
    );
    if (saved && mounted) _reload();
  }

  Future<void> _deleteReview(Review review) async {
    final confirmed = await _confirm('Hapus ulasan?', 'Ulasan Anda akan dihapus.');
    if (!confirmed || !mounted) return;
    final success = await context.read<ReviewCubit>().deleteReview(review.id);
    if (success && mounted) _reload();
  }

  Future<void> _deleteProduct(Product product) async {
    final confirmed = await _confirm(
      'Hapus produk?',
      'Produk "${product.name}" akan dihapus permanen.',
    );
    if (!confirmed || !mounted) return;
    final success = await context.read<ProductCubit>().deleteProduct(
      product.id,
    );
    if (success && mounted) Navigator.pop(context);
  }

  Future<bool> _confirm(String title, String message) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.merah),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    return result == true;
  }

  @override
  Widget build(BuildContext context) {
    final me = context.watch<AuthCubit>().state.user;

    return BlocBuilder<ProductCubit, ProductState>(
      builder: (context, state) {
        final matches = state.products.where((p) => p.id == widget.productId);
        if (matches.isEmpty) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final product = matches.first;
        final isOwner = me != null && me.id == product.userId;

        return Scaffold(
          appBar: AppBar(
            actions: [
              if (isOwner) ...[
                IconButton(
                  tooltip: 'Ubah produk',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductFormPage(product: product),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Hapus produk',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: state.isSaving
                      ? null
                      : () => _deleteProduct(product),
                ),
              ],
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
            children: [
              Center(child: ProductPhoto(product: product, size: 220)),
              const SizedBox(height: 24),
              Text(
                product.name,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                  color: AppColors.tinta,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                formatRupiah(product.price),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.hijau,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Dijual oleh ${product.storeName}',
                style: const TextStyle(color: AppColors.abu),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _Fact(label: 'Kategori', value: product.category),
                  const SizedBox(width: 12),
                  _Fact(
                    label: 'Stok',
                    value: product.stock == 0 ? 'habis' : '${product.stock}',
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                product.description,
                style: const TextStyle(
                  color: AppColors.tinta,
                  height: 1.55,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 32),
              _buildReviews(product, me?.id),
            ],
          ),
        );
      },
    );
  }

  Widget _buildReviews(Product product, int? myId) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Ulasan',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.tinta,
                ),
              ),
            ),
            if (product.reviews.isNotEmpty) ...[
              const Icon(Icons.star_rounded, color: AppColors.kunyit),
              const SizedBox(width: 4),
              Text(
                '${product.averageRating.toStringAsFixed(1)} (${product.reviews.length})',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        if (product.reviews.isEmpty)
          const Text(
            'Belum ada ulasan untuk produk ini.',
            style: TextStyle(color: AppColors.abu),
          )
        else
          for (final review in product.reviews)
            _ReviewTile(
              review: review,
              isMine: myId == review.userId,
              onEdit: () => _editReview(review),
              onDelete: () => _deleteReview(review),
            ),
        const SizedBox(height: 16),
        OutlinedButton(onPressed: _writeReview, child: const Text('Tulis ulasan')),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  final String label;
  final String value;

  const _Fact({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.hijauMuda,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: AppColors.abu, fontSize: 12),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.tinta,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final Review review;
  final bool isMine;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ReviewTile({
    required this.review,
    required this.isMine,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 8, 14),
        decoration: BoxDecoration(
          color: AppColors.kertas,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.garis),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    review.userName,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  RatingStars(rating: review.rating),
                  if (review.comment != null && review.comment!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(review.comment!, style: const TextStyle(height: 1.4)),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    formatTanggal(review.createdAt),
                    style: const TextStyle(color: AppColors.abu, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (isMine)
              Column(
                children: [
                  IconButton(
                    tooltip: 'Ubah ulasan',
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: onEdit,
                  ),
                  IconButton(
                    tooltip: 'Hapus ulasan',
                    icon: const Icon(Icons.delete_outline, size: 20),
                    onPressed: onDelete,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
