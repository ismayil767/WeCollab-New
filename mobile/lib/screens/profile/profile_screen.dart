import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../../widgets/badges.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final creator = state.creator;
    if (creator == null) return const Scaffold(body: LoadingView());

    final delivered = state.content.length;

    return Scaffold(
      backgroundColor: AppColors.page,
      appBar: AppBar(
        toolbarHeight: 62,
        title: const Padding(
          padding: EdgeInsets.only(left: 4),
          child: Text('Profile', style: AppText.h1),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: Insets.sm),
            child: AppIconButton(
              icon: Icons.edit_outlined,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const EditProfileScreen(),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(Insets.page),
        children: [
          AppCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Avatar(
                      image: creator.avatar,
                      name: creator.name,
                      size: 64,
                      ring: true,
                    ),
                    Gaps.w16,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  creator.name,
                                  style: AppText.h2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (creator.verified) ...[
                                Gaps.w6,
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 17,
                                  color: AppColors.accent,
                                ),
                              ],
                            ],
                          ),
                          Gaps.h4,
                          Text('@${creator.handle}', style: AppText.caption),
                          Gaps.h4,
                          Text(
                            '${creator.city} · '
                            '${creator.categories.join(', ')}',
                            style: AppText.micro,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if ((creator.bio ?? '').isNotEmpty) ...[
                  Gaps.h16,
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(creator.bio!, style: AppText.bodySm),
                  ),
                ],
              ],
            ),
          ),
          Gaps.h16,
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: StatTile(
                    value: Fmt.compact(creator.followers),
                    label: 'Followers',
                  ),
                ),
                Expanded(
                  child: StatTile(
                    value: Fmt.compact(creator.avgViews),
                    label: 'Avg views',
                  ),
                ),
                Expanded(
                  child: StatTile(
                    value: Fmt.percent(creator.engagementRate),
                    label: 'Engagement',
                  ),
                ),
              ],
            ),
          ),
          Gaps.h24,
          const SectionHeader('Your track record'),
          Gaps.h12,
          AppCard(
            child: Column(
              children: [
                DetailRow(
                  icon: Icons.handshake_outlined,
                  label: 'Collabs completed',
                  value: '${creator.collabsCompleted}',
                ),
                DetailRow(
                  icon: Icons.play_circle_outline,
                  label: 'Pieces delivered',
                  value: '$delivered',
                ),
                DetailRow(
                  icon: Icons.star_outline_rounded,
                  label: 'Venue rating',
                  value: creator.rating == 0
                      ? 'No ratings yet'
                      : '${creator.rating} / 5',
                ),
                DetailRow(
                  icon: Icons.event_busy_outlined,
                  label: 'No-shows',
                  value: '${creator.noShows}',
                ),
              ],
            ),
          ),
          Gaps.h24,
          const SectionHeader('Connected accounts'),
          Gaps.h12,
          AppCard(
            child: Column(
              children: [
                _SocialRow(
                  icon: Icons.camera_alt_outlined,
                  platform: 'Instagram',
                  handle: creator.instagram,
                ),
                const Divider(height: 20),
                _SocialRow(
                  icon: Icons.music_note_outlined,
                  platform: 'TikTok',
                  handle: creator.tiktok,
                ),
              ],
            ),
          ),
          Gaps.h24,
          const SectionHeader('Settings'),
          Gaps.h12,
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _SettingsRow(
                  icon: Icons.notifications_none_rounded,
                  label: 'Notifications',
                  onTap: () => _todo(context),
                ),
                const Divider(height: 1),
                _SettingsRow(
                  icon: Icons.lock_outline_rounded,
                  label: 'Log in and security',
                  onTap: () => _todo(context),
                ),
                const Divider(height: 1),
                _SettingsRow(
                  icon: Icons.help_outline_rounded,
                  label: 'Help and support',
                  onTap: () => _todo(context),
                ),
              ],
            ),
          ),
          Gaps.h16,
          AppButton(
            label: 'Log out',
            block: true,
            size: AppButtonSize.lg,
            variant: AppButtonVariant.secondary,
            onPressed: state.signOut,
          ),
          Gaps.h24,
          Center(
            child: Text('WeCollab for creators · 0.1.0', style: AppText.micro),
          ),
          Gaps.h24,
        ],
      ),
    );
  }

  static void _todo(BuildContext context) =>
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not built yet.')),
      );
}

class _SocialRow extends StatelessWidget {
  const _SocialRow({
    required this.icon,
    required this.platform,
    required this.handle,
  });

  final IconData icon;
  final String platform;
  final String? handle;

  @override
  Widget build(BuildContext context) {
    final connected = (handle ?? '').isNotEmpty;
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.ink3),
        Gaps.w12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(platform, style: AppText.label),
              if (connected) ...[
                Gaps.h4,
                Text('@$handle', style: AppText.caption),
              ],
            ],
          ),
        ),
        if (connected)
          const AppBadge('Connected', tone: BadgeTone.success, dense: true)
        else
          AppButton(
            label: 'Connect',
            size: AppButtonSize.sm,
            variant: AppButtonVariant.secondary,
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('$platform OAuth runs through the API.'),
              ),
            ),
          ),
      ],
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Insets.lg,
          vertical: Insets.lg,
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.ink3),
            Gaps.w12,
            Expanded(child: Text(label, style: AppText.label)),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.faint,
            ),
          ],
        ),
      ),
    );
  }
}
