import 'package:flutter/material.dart';

import '../utils/helpers/context_ext.dart';

class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.value,
    this.onChanged,
    this.size = 22,
  });

  final double value;
  final ValueChanged<int>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final n = i + 1;
        final icon = value >= n
            ? Icons.star_rounded
            : value >= n - 0.5
            ? Icons.star_half_rounded
            : Icons.star_outline_rounded;
        final star = Icon(icon, size: size, color: c.warning);
        return onChanged == null
            ? star
            : GestureDetector(
                onTap: () => onChanged!(n),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: star,
                ),
              );
      }),
    );
  }
}
