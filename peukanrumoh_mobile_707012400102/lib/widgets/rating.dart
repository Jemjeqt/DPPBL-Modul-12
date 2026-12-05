import 'package:flutter/material.dart';

import '../config/app_theme.dart';

/// Menampilkan rating 1-5 sebagai bintang.
class RatingStars extends StatelessWidget {
  final int rating;
  final double size;

  const RatingStars({super.key, required this.rating, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        return Icon(
          i < rating ? Icons.star_rounded : Icons.star_outline_rounded,
          size: size,
          color: i < rating ? AppColors.kunyit : AppColors.garis,
        );
      }),
    );
  }
}

/// Memilih rating 1-5 dengan mengetuk bintang.
class RatingPicker extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const RatingPicker({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(5, (i) {
        final selected = i < value;
        return IconButton(
          tooltip: 'Beri ${i + 1} bintang',
          iconSize: 38,
          onPressed: () => onChanged(i + 1),
          icon: Icon(
            selected ? Icons.star_rounded : Icons.star_outline_rounded,
            color: selected ? AppColors.kunyit : AppColors.garis,
          ),
        );
      }),
    );
  }
}
