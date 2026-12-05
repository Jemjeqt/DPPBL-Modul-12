import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/review_cubit.dart';
import '../cubits/review_state.dart';
import '../models/review.dart';
import '../utils/helpers.dart';
import 'app_text_field.dart';
import 'primary_button.dart';
import 'rating.dart';

/// Lembar isian ulasan.
///   - review == null -> TULIS ulasan (POST /reviews)
///   - review != null -> UBAH ulasan  (PATCH /reviews/{id})
/// Mengembalikan true jika ulasan tersimpan.
Future<bool> showReviewSheet(
  BuildContext context, {
  required int productId,
  Review? review,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => BlocProvider.value(
      value: context.read<ReviewCubit>(),
      child: _ReviewSheet(productId: productId, review: review),
    ),
  );
  return saved == true;
}

class _ReviewSheet extends StatefulWidget {
  final int productId;
  final Review? review;

  const _ReviewSheet({required this.productId, this.review});

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  late final TextEditingController _commentController;
  late int _rating;

  bool get isEdit => widget.review != null;

  @override
  void initState() {
    super.initState();
    _rating = widget.review?.rating ?? 0;
    _commentController = TextEditingController(
      text: widget.review?.comment ?? '',
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_rating == 0) {
      showMessage('Pilih jumlah bintang dulu', isError: true);
      return;
    }
    final cubit = context.read<ReviewCubit>();
    final comment = _commentController.text.trim();

    final success = isEdit
        ? await cubit.updateReview(widget.review!.id, _rating, comment)
        : await cubit.createReview(widget.productId, _rating, comment);

    if (success && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        MediaQuery.viewInsetsOf(context).bottom + 28,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isEdit ? 'Ubah ulasan' : 'Tulis ulasan',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.tinta,
            ),
          ),
          const SizedBox(height: 8),
          RatingPicker(
            value: _rating,
            onChanged: (value) => setState(() => _rating = value),
          ),
          const SizedBox(height: 8),
          AppTextField(
            controller: _commentController,
            label: 'Komentar (opsional)',
            maxLines: 3,
          ),
          const SizedBox(height: 20),
          BlocBuilder<ReviewCubit, ReviewState>(
            builder: (context, state) {
              return PrimaryButton(
                text: isEdit ? 'Simpan perubahan' : 'Kirim ulasan',
                isLoading: state.isSaving,
                onPressed: _save,
              );
            },
          ),
        ],
      ),
    );
  }
}
