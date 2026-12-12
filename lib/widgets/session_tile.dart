import 'package:flutter/material.dart';

import '../models/study_session_model.dart';
import '../utils/helpers/context_ext.dart';
import '../utils/helpers/format_helper.dart';
import '../utils/strings/app_strings.dart';
import 'soft_card.dart';

/// Row in the "Recent Sessions" list.
class SessionTile extends StatelessWidget {
  const SessionTile({super.key, required this.session, this.onTap});

  final StudySessionModel session;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ok = session.isCompleted;
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      radius: 18,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ok ? c.primary : c.card,
              border: ok ? null : Border.all(color: c.border, width: 2),
            ),
            child: ok
                ? Icon(Icons.check_rounded, size: 18, color: c.onPrimary)
                : Icon(Icons.close_rounded, size: 16, color: c.textMuted),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall?.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${FormatHelper.time(session.startedAt)} · '
                  '${session.durationMinutes} min · '
                  '${ok ? AppStrings.completed : AppStrings.cancelled}',
                  style: context.text.bodySmall?.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (session.points > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: c.accentFocusBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '+${session.points} ${AppStrings.points}',
                style: context.text.labelSmall?.copyWith(
                  color: c.accentFocus,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
