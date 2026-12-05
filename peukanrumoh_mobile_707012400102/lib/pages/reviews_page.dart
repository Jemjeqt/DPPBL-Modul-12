import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/review_cubit.dart';
import '../cubits/review_state.dart';
import '../models/review.dart';
import '../utils/helpers.dart';
import '../widgets/info_view.dart';
import '../widgets/rating.dart';
import '../widgets/review_sheet.dart';
import 'product_detail_page.dart';

// ============================================================
// HALAMAN ULASAN  (GET /api/peukanrumoh/reviews)
// ============================================================
// Data kedua yang berelasi dengan produk: setiap ulasan menunjuk
// ke satu produk lewat product_id.

class ReviewsPage extends StatefulWidget {
  const ReviewsPage({super.key});

  @override
  State<ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPage> {
  @override
  void initState() {
    super.initState();
    context.read<ReviewCubit>().loadReviews();
  }

  Future<void> _delete(Review review) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus ulasan?'),
        content: const Text('Ulasan Anda akan dihapus.'),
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
    if (confirmed != true || !mounted) return;
    await context.read<ReviewCubit>().deleteReview(review.id);
  }

  @override
  Widget build(BuildContext context) {
    final myId = context.watch<AuthCubit>().state.user?.id;

    return Scaffold(
      appBar: AppBar(title: const Text('Ulasan produk')),
      body: BlocBuilder<ReviewCubit, ReviewState>(
        builder: (context, state) {
          final cubit = context.read<ReviewCubit>();

          if (state.isLoading && state.reviews.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.errorText != null && state.reviews.isEmpty) {
            return InfoView(
              icon: Icons.cloud_off_rounded,
              title: 'Gagal terhubung ke server',
              subtitle: state.errorText!,
              buttonText: 'Coba lagi',
              onPressed: cubit.loadReviews,
            );
          }
          if (state.reviews.isEmpty) {
            return const InfoView(
              icon: Icons.rate_review_outlined,
              title: 'Belum ada ulasan',
              subtitle: 'Tulis ulasan dari halaman detail produk.',
            );
          }

          return RefreshIndicator(
            onRefresh: cubit.loadReviews,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              itemCount: state.reviews.length,
              itemBuilder: (context, index) {
                final review = state.reviews[index];
                return _ReviewItem(
                  review: review,
                  isMine: myId == review.userId,
                  onEdit: () => showReviewSheet(
                    context,
                    productId: review.productId,
                    review: review,
                  ),
                  onDelete: () => _delete(review),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _ReviewItem extends StatelessWidget {
  final Review review;
  final bool isMine;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ReviewItem({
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
        padding: const EdgeInsets.fromLTRB(20, 16, 8, 14),
        decoration: BoxDecoration(
          color: AppColors.kertas,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.garis),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ProductDetailPage(productId: review.productId),
                      ),
                    ),
                    child: Text(
                      review.productName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.hijau,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  RatingStars(rating: review.rating),
                  if (review.comment != null && review.comment!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(review.comment!, style: const TextStyle(height: 1.4)),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    '${review.userName}  |  ${formatTanggal(review.createdAt)}',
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
