import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class RatingSummary extends StatelessWidget {
  final double averageRating;
  final int reviewCount;

  const RatingSummary({
    super.key,
    required this.averageRating,
    required this.reviewCount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          averageRating.toStringAsFixed(1),
          style: Theme.of(context).textTheme.displaySmall,
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RatingBarIndicator(
              rating: averageRating,
              itemSize: 16,
              itemBuilder: (_, __) =>
                  Icon(Icons.star, color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(height: 2),
            Text(
              '$reviewCount reviews',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ],
    );
  }
}
