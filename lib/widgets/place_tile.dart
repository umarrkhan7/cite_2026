import 'package:flutter/material.dart';

import '../models/place_model.dart';
import '../utils/helpers/context_ext.dart';
import '../utils/helpers/geo_helper.dart';
import 'soft_card.dart';

class PlaceTile extends StatelessWidget {
  const PlaceTile({
    super.key,
    required this.place,
    required this.isFavourite,
    required this.onTap,
    required this.onFavourite,
    this.rating,
  });

  /// (average, count) from reviews, if any.
  final (double, int)? rating;

  final PlaceModel place;
  final bool isFavourite;
  final VoidCallback onTap;
  final VoidCallback onFavourite;

  IconData get _icon => switch (place.category) {
    'Library' => Icons.local_library_rounded,
    'Café' => Icons.local_cafe_rounded,
    _ => Icons.school_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SoftCard(
      onTap: onTap,
      radius: 20,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 56,
              height: 56,
              color: c.accentFocusBg,
              child: place.photoUrl == null
                  ? Icon(_icon, color: c.accentFocus)
                  : Image.network(
                      place.photoUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          Icon(_icon, color: c.accentFocus),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        place.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall?.copyWith(
                          color: c.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (place.isFeatured) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.verified_rounded, size: 16, color: c.primary),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  place.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: c.textSecondary,
                  ),
                ),
                if (place.distanceMeters != null) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Icon(Icons.near_me_rounded, size: 14, color: c.primary),
                      const SizedBox(width: 4),
                      Text(
                        GeoHelper.format(place.distanceMeters),
                        style: context.text.labelSmall?.copyWith(
                          color: c.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (rating != null) ...[
                        Text('  ·  ', style: TextStyle(color: c.textMuted)),
                        Icon(Icons.star_rounded, size: 14, color: c.warning),
                        Text(
                          ' ${rating!.$1.toStringAsFixed(1)} (${rating!.$2})',
                          style: context.text.labelSmall?.copyWith(
                            color: c.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                      if (place.category.isNotEmpty) ...[
                        Text('  ·  ', style: TextStyle(color: c.textMuted)),
                        Text(
                          place.category,
                          style: context.text.labelSmall?.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: onFavourite,
            icon: Icon(
              isFavourite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: isFavourite ? c.error : c.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
