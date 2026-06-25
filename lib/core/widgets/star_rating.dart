import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class StarRating extends StatelessWidget {
  final double rating;
  final int maxStars;
  final double size;
  final bool interactive;
  final ValueChanged<double>? onChanged;

  const StarRating({
    super.key,
    this.rating = 0,
    this.maxStars = 5,
    this.size = 20,
    this.interactive = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(maxStars, (index) {
        final starValue = index + 1;
        final isFull = rating >= starValue;
        final isHalf = !isFull && rating >= starValue - 0.5;

        return GestureDetector(
          onTap: interactive ? () => onChanged?.call(starValue.toDouble()) : null,
          onHorizontalDragEnd: interactive
              ? (details) {
                  onChanged?.call(starValue.toDouble());
                }
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: Icon(
              isFull ? Icons.star : (isHalf ? Icons.star_half : Icons.star_border),
              color: AppColors.accent,
              size: size,
            ),
          ),
        );
      }),
    );
  }
}

class InteractiveStarRating extends StatefulWidget {
  final double initialRating;
  final ValueChanged<double> onChanged;

  const InteractiveStarRating({
    super.key,
    this.initialRating = 0,
    required this.onChanged,
  });

  @override
  State<InteractiveStarRating> createState() => _InteractiveStarRatingState();
}

class _InteractiveStarRatingState extends State<InteractiveStarRating> {
  late double _rating;

  @override
  void initState() {
    super.initState();
    _rating = widget.initialRating;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StarRating(
          rating: _rating,
          size: 36,
          interactive: true,
          onChanged: (value) {
            setState(() => _rating = value);
            widget.onChanged(value);
          },
        ),
        const SizedBox(height: 8),
        Text(
          _rating == 0 ? 'Tap to rate' : '$_rating / 5',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
