import 'package:flutter/material.dart';

import '../../utils/helpers/context_ext.dart';
import '../../utils/strings/app_strings.dart';
import '../../widgets/soft_card.dart';

class InfoSection {
  const InfoSection(this.icon, this.title, this.body);
  final IconData icon;
  final String title;
  final String body;
}

/// Shared layout for Privacy policy, About and FAQs.
class InfoView extends StatelessWidget {
  const InfoView({
    super.key,
    required this.title,
    required this.heroIcon,
    required this.subtitle,
    required this.sections,
    this.expandable = false,
  });

  final String title;
  final IconData heroIcon;
  final String subtitle;
  final List<InfoSection> sections;
  final bool expandable;

  static const privacy = InfoView(
    title: AppStrings.privacyPolicy,
    heroIcon: Icons.privacy_tip_rounded,
    subtitle: 'How Beat the Scroll handles your data',
    sections: [
      InfoSection(
        Icons.person_rounded,
        'What we store',
        'Your email, display name, profile picture, focus sessions, points, streak, daily goal, favourite places and reviews. This is needed for the app to work.',
      ),
      InfoSection(
        Icons.location_on_rounded,
        'Your location',
        'GPS is used only on your phone to find nearby study places and calculate distances. Your location is never saved to our database.',
      ),
      InfoSection(
        Icons.lock_rounded,
        'Who can see it',
        'Row-level security means only you can read your sessions and favourites. Reviews are visible to other students. Admins can see account and activity data to manage the app.',
      ),
      InfoSection(
        Icons.smart_toy_rounded,
        'Scroll Buddy assistant',
        'When you chat, your question and a short summary of your own progress are sent to the AI service to answer you. Nothing about other users is shared.',
      ),
      InfoSection(
        Icons.delete_rounded,
        'Your choices',
        'You can edit your name, picture and password in Settings, and ask the admin to delete your account at any time.',
      ),
    ],
  );

  static const about = InfoView(
    title: AppStrings.aboutApp,
    heroIcon: Icons.hourglass_bottom_rounded,
    subtitle: 'Focus more. Scroll less.',
    sections: [
      InfoSection(
        Icons.flag_rounded,
        'Our mission',
        'Students lose hours to social media. Beat the Scroll turns focus into a game: study sessions earn points, streaks and badges.',
      ),
      InfoSection(
        Icons.timer_rounded,
        'Focus timer',
        '25, 45, 60 minutes or your own length. Points are verified by the server, so they are always fair.',
      ),
      InfoSection(
        Icons.place_rounded,
        'Study places',
        'Find libraries, cafes and study centres near you, read reviews, and save favourites.',
      ),
      InfoSection(
        Icons.menu_book_rounded,
        'Scroll Buddy',
        'Your in-app assistant that knows your progress and how the app works.',
      ),
      InfoSection(
        Icons.info_rounded,
        AppStrings.appVersion,
        AppStrings.madeFor,
      ),
    ],
  );

  static const faqs = InfoView(
    title: AppStrings.faqs,
    heroIcon: Icons.help_rounded,
    subtitle: 'Quick answers to common questions',
    expandable: true,
    sections: [
      InfoSection(
        Icons.star_rounded,
        'How do I earn points?',
        'Complete a focus session. You get 1 point per minute, plus 10 bonus points for sessions of 45 minutes or more.',
      ),
      InfoSection(
        Icons.pause_circle_rounded,
        'Why did my timer pause?',
        'Leaving the app pauses the timer automatically. Time spent outside the app does not count.',
      ),
      InfoSection(
        Icons.local_fire_department_rounded,
        'How do streaks work?',
        'Finish at least one session every day. Missing a day resets your streak to zero.',
      ),
      InfoSection(
        Icons.block_rounded,
        'Why did I get no points?',
        'Points are only given if the full time really passed on the server, and only once per session. Starting a new session on another phone cancels the old one.',
      ),
      InfoSection(
        Icons.location_off_rounded,
        'Places are not loading',
        'Turn on GPS, allow location permission, and check your internet. Saved results are shown when you are offline.',
      ),
      InfoSection(
        Icons.rate_review_rounded,
        'Can I edit my review?',
        'Yes. Open the place and submit again; it updates your existing review.',
      ),
      InfoSection(
        Icons.palette_rounded,
        'Can I change the colours?',
        'Yes. Go to Settings to choose light, dark or system theme and your own accent colour.',
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 200,
            backgroundColor: c.primary,
            foregroundColor: c.onPrimary,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(title, style: TextStyle(color: c.onPrimary)),
              background: Container(
                decoration: BoxDecoration(gradient: c.primaryGradient),
                alignment: Alignment.center,
                padding: const EdgeInsets.only(bottom: 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(heroIcon, size: 56, color: c.onPrimary),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: c.onPrimary.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList.separated(
              itemCount: sections.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final s = sections[i];
                final icon = Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: c.accentFocusBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(s.icon, color: c.accentFocus, size: 20),
                );
                final titleText = Text(
                  s.title,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                );
                final body = Text(
                  s.body,
                  style: TextStyle(color: c.textSecondary, height: 1.45),
                );
                return SoftCard(
                  padding: expandable
                      ? const EdgeInsets.symmetric(vertical: 4)
                      : const EdgeInsets.all(16),
                  child: expandable
                      ? Theme(
                          data: Theme.of(
                            context,
                          ).copyWith(dividerColor: c.card),
                          child: ExpansionTile(
                            leading: icon,
                            title: titleText,
                            childrenPadding: const EdgeInsets.fromLTRB(
                              16,
                              0,
                              16,
                              16,
                            ),
                            children: [body],
                          ),
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            icon,
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  titleText,
                                  const SizedBox(height: 6),
                                  body,
                                ],
                              ),
                            ),
                          ],
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
