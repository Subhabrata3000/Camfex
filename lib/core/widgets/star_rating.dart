import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class StarRating extends StatelessWidget {
  final double rating;
  final double size;
  const StarRating({super.key, required this.rating, this.size = 14});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        if (i < rating.floor()) {
          return Icon(Icons.star_rounded, color: AppColors.gold, size: size);
        } else if (i < rating) {
          return Icon(Icons.star_half_rounded, color: AppColors.gold, size: size);
        }
        return Icon(Icons.star_outline_rounded, color: AppColors.grey, size: size);
      }),
    );
  }
}
