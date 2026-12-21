import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/creator.dart';
import '../../models/review.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import '../../widgets/flow.dart';
import '../../widgets/pills.dart';
import '../settings/settings_screen.dart';
import 'edit_profile_screen.dart';
import 'profile_pages.dart';

/// Profile: white cards on the tinted page — identity, stats, accounts,
/// interests, portfolio, reviews.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final creator = context.select<AppState, Creator?>((s) => s.creator);
    if (creator == null) return const LoadingView();

    return Container(
      color: AppColors.page,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Layout.gutter,
                8,
                Layout.gutter,
                8,
              ),
              child: SizedBox(
                height: 40,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text('Profile', style: AppText.h5),
                    Align(
                      alignment: Alignment.centerRight,
                      child: LinkButton(
                        label: 'Edit',
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const EditProfileScreen(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  Layout.gutter,
                  0,
                  Layout.gutter,
                  Layout.navClearance,
                ),
                children: [
                  _IdentityCard(creator: creator),
                  Gaps.h16,
                  _StatsCard(creator: creator),
                  Gaps.h16,
                  _AccountsCard(creator: creator),
                  if (creator.interests.isNotEmpty) ...[
                    Gaps.h16,
                    _InterestsCard(creator: creator),
                  ],
                  if (creator.portfolio.isNotEmpty) ...[
                    Gaps.h16,
                    _PortfolioCard(creator: creator),
                  ],
                  if (creator.reviews.isNotEmpty) ...[
                    Gaps.h16,
                    _ReviewsCard(creator: creator),
                  ],
                  Gaps.h16,
                  SectionCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        MenuRow(
                          icon: Icons.bookmark_border_rounded,
                          title: 'Saved campaigns',
                          onTap: () => _go(context, const SavedCampaignsScreen()),
                        ),
                        const Divider(height: 1),
                        MenuRow(
                          icon: Icons.person_add_alt_outlined,
                          title: 'Invite a friend',
                          onTap: () => _go(context, const InviteScreen()),
                        ),
                        const Divider(height: 1),
                        MenuRow(
                          icon: Icons.settings_outlined,
                          title: 'Settings',
                          onTap: () => _go(context, const SettingsScreen()),
                        ),
                      ],
                    ),
                  ),
                  Gaps.h24,
                  if (creator.memberSince != null)
                    Center(
                      child: Text(
                        'On WeCollab since '
                        '${Fmt.date(creator.memberSince!).split(' ').last} '
                        '${creator.memberSince!.year}',
                        style: AppText.sub,
                      ),
                    ),
                  Gaps.h16,
                  Center(
                    child: AppButton(
                      label: 'Sign out',
                      variant: AppButtonVariant.secondary,
                      block: false,
                      height: 44,
                      onPressed: () => context.read<AppState>().signOut(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _go(BuildContext context, Widget page) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => page));

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({required this.creator});

  final Creator creator;

  @override
  Widget build(BuildContext context) {
    final meta = [
      creator.city,
      if (creator.age != null) '${creator.age}',
      ...creator.categories,
    ].join(' · ');

    return SectionCard(
      child: Column(
        children: [
          Avatar(name: creator.name, image: creator.avatar, size: 84),
          Gaps.h16,
          Text(creator.name, style: AppText.h1),
          Gaps.h4,
          Text(meta, style: AppText.body),
          if (creator.bio != null && creator.bio!.isNotEmpty) ...[
            Gaps.h16,
            Text(
              creator.bio!,
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: AppColors.ink),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.creator});

  final Creator creator;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _stat('${creator.collabsCompleted}', 'Collabs'),
            const VerticalDivider(width: 1, color: AppColors.line),
            _stat(
              creator.rating.toStringAsFixed(1),
              'Rating',
              trailing: const Icon(
                Icons.star_rounded,
                size: 16,
                color: AppColors.amber,
              ),
            ),
            const VerticalDivider(width: 1, color: AppColors.line),
            _stat('${creator.completionRate}%', 'Completed'),
          ],
        ),
      ),
    );
  }

  Widget _stat(String value, String label, {Widget? trailing}) => Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(value, style: AppText.h1),
                if (trailing != null) ...[Gaps.w4, trailing],
              ],
            ),
            Gaps.h2,
            Text(label, style: AppText.sub),
          ],
        ),
      );
}

class _AccountsCard extends StatelessWidget {
  const _AccountsCard({required this.creator});

  final Creator creator;

  @override
  Widget build(BuildContext context) {
    final rows = <({IconData icon, String handle, String meta})>[
      if (creator.instagram != null)
        (
          icon: Icons.camera_alt_outlined,
          handle: '@${creator.instagram}',
          meta: '${Fmt.compact(creator.followers)} followers · Instagram',
        ),
      if (creator.tiktok != null)
        (
          icon: Icons.music_note_rounded,
          handle: '@${creator.tiktok}',
          meta: '${Fmt.compact((creator.followers * 0.65).round())} '
              'followers · TikTok',
        ),
    ];

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardHeading('Accounts', actionLabel: 'Manage',
            onAction: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ConnectedAccountsScreen(),
              ),
            )),
          Gaps.h8,
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.line2),
                    ),
                    child: Icon(rows[i].icon, size: 18, color: AppColors.ink),
                  ),
                  Gaps.w12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                rows[i].handle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.h5,
                              ),
                            ),
                            if (creator.verified) ...[
                              Gaps.w6,
                              const Icon(
                                Icons.verified_rounded,
                                size: 16,
                                color: AppColors.accent,
                              ),
                            ],
                          ],
                        ),
                        Gaps.h2,
                        Text(rows[i].meta, style: AppText.sub),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InterestsCard extends StatelessWidget {
  const _InterestsCard({required this.creator});

  final Creator creator;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardHeading(
            'Interests',
            actionLabel: 'Edit',
            onAction: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const InterestsScreen(),
              ),
            ),
          ),
          Gaps.h16,
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final i in creator.interests) TagPill(i),
            ],
          ),
        ],
      ),
    );
  }
}

class _PortfolioCard extends StatelessWidget {
  const _PortfolioCard({required this.creator});

  final Creator creator;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardHeading(
            'Portfolio',
            actionLabel: 'Manage',
            onAction: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PortfolioScreen(),
              ),
            ),
          ),
          Gaps.h16,
          LayoutBuilder(
            builder: (context, box) {
              final w = (box.maxWidth - 12 * 2) / 3;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final p in creator.portfolio)
                    AppImage(
                      p,
                      width: w,
                      height: w * 4 / 3,
                      radius: Corners.tile,
                      placeholderSeed: p,
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ReviewsCard extends StatelessWidget {
  const _ReviewsCard({required this.creator});

  final Creator creator;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardHeading(
            'Reviews',
            actionLabel: 'See all ${creator.reviews.length}',
            onAction: () {},
          ),
          Gaps.h8,
          for (var i = 0; i < creator.reviews.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            _ReviewRow(review: creator.reviews[i]),
          ],
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(name: review.venueName, size: 32),
              Gaps.w10,
              Expanded(
                child: Text(
                  review.venueName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.h5,
                ),
              ),
              for (var i = 0; i < 5; i++)
                Icon(
                  i < review.rating
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  size: 15,
                  color: AppColors.amber,
                ),
            ],
          ),
          Gaps.h10,
          Text(
            '“${review.quote}”',
            style: AppText.body.copyWith(color: AppColors.ink),
          ),
          Gaps.h8,
          Text(
            '${review.campaignName} · ${Fmt.date(review.at).split(' ').last} '
            '${review.at.year}',
            style: AppText.sub,
          ),
        ],
      ),
    );
  }
}
