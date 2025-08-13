import 'package:flutter/material.dart';

class RatingBar extends StatelessWidget {
  final double rating;
  final double iconSize;
  final Color color;

  const RatingBar({
    super.key,
    required this.rating,
    this.iconSize = 16,
    this.color = Colors.amber,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ...List.generate(5, (index) {
          return Icon(
            index < rating.floor()
                ? Icons.star
                : index < rating
                ? Icons.star_half
                : Icons.star_border,
            size: iconSize,
            color: color,
          );
        }),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: TextStyle(
            fontSize: iconSize - 2,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}