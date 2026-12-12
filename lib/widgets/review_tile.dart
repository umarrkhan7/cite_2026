import 'package:flutter/material.dart';

import '../models/review_model.dart';
import '../utils/helpers/context_ext.dart';
import 'soft_card.dart';
import 'star_rating.dart';

class ReviewTile extends StatelessWidget {
  const ReviewTile({
    super.key,
    required this.review,
    this.subtitle,
    this.trailing,
    this.tag,
  });
  final ReviewModel review;
  final String? subtitle;
  final Widget? trailing;
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = review.createdAt;
    return SoftCard(
      radius: 18,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: c.accentFocusBg,
                child: Text(
                  review.userName.isEmpty
                      ? '?'
                      : review.userName[0].toUpperCase(),
                  style: TextStyle(
                    color: c.accentFocus,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.userName,
                      style: TextStyle(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle ?? '${d.day}/${d.month}/${d.year}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (tag != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: c.error.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tag!,
                    style: context.text.labelSmall?.copyWith(
                      color: c.error,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              StarRating(value: review.rating.toDouble(), size: 16),
            ],
          ),
          const SizedBox(height: 8),
          Text(review.comment, style: TextStyle(color: c.textSecondary)),
          ?trailing,
        ],
      ),
    );
  }
}
