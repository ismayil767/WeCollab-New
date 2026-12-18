import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/campaign.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../../widgets/badges.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import 'apply_sheet.dart';

class CampaignDetailScreen extends StatelessWidget {
  const CampaignDetailScreen({super.key, required this.campaign});

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    final creator = context.select<AppState, int>(
      (s) => s.creator?.followers ?? 0,
    );
    final qualifies = creator >= campaign.minFollowers;

    return Scaffold(
      backgroundColor: AppColors.page,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppColors.white,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: AppIconButton(
                icon: Icons.arrow_back_rounded,
                background: AppColors.white,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(6),
                child: AppIconButton(
                  icon: Icons.bookmark_border_rounded,
                  background: AppColors.white,
                  onPressed: () =>
                      ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Saved to your list.')),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _Gallery(campaign: campaign),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(Insets.page),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AppBadge.campaignType(campaign.type),
                      Gaps.w6,
                      if (campaign.applicationDeadline != null)
                        AppBadge(
                          Fmt.countdown(campaign.applicationDeadline!),
                          icon: Icons.schedule,
                          tone: BadgeTone.neutral,
                        ),
                      const Spacer(),
                      if (!campaign.isFull)
                        Text(
                          '${campaign.spotsLeft} of '
                          '${campaign.creatorsNeeded} spots left',
                          style: AppText.caption,
                        ),
                    ],
                  ),
                  Gaps.h12,
                  Text(campaign.name, style: AppText.h1),
                  Gaps.h8,
                  Text(campaign.offerSummary, style: AppText.bodyLg),
                  Gaps.h20,
                  _VenueRow(campaign: campaign),
                  Gaps.h20,
                  if (!qualifies) ...[
                    _Notice(
                      icon: Icons.info_outline_rounded,
                      tone: AppColors.infoSoft,
                      fg: AppColors.info,
                      text: 'This venue asks for '
                          '${Fmt.compact(campaign.minFollowers)}+ followers. '
                          'You can still apply, but you may not be picked.',
                    ),
                    Gaps.h20,
                  ],
                  const SectionHeader('What you get'),
                  Gaps.h12,
                  AppCard(
                    child: Column(
                      children: [
                        DetailRow(
                          icon: Icons.redeem_outlined,
                          label: 'Offer',
                          value: campaign.offerSummary,
                        ),
                        if (campaign.fee != null)
                          DetailRow(
                            icon: Icons.payments_outlined,
                            label: 'Fee',
                            value: Fmt.money(campaign.fee!),
                          ),
                        DetailRow(
                          icon: Icons.group_outlined,
                          label: 'Guests',
                          value: campaign.guestsAllowed == 1
                              ? 'Just you'
                              : 'You + ${campaign.guestsAllowed - 1}',
                        ),
                      ],
                    ),
                  ),
                  Gaps.h24,
                  const SectionHeader('What you deliver'),
                  Gaps.h12,
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final d in campaign.deliverables)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: const BoxDecoration(
                                    color: AppColors.accentSoft,
                                    borderRadius: Corners.rSm,
                                  ),
                                  child: Icon(
                                    _iconFor(d),
                                    size: 15,
                                    color: AppColors.accent,
                                  ),
                                ),
                                Gaps.w12,
                                Expanded(
                                  child: Text(d.label, style: AppText.bodyMd),
                                ),
                              ],
                            ),
                          ),
                        const Divider(height: 20),
                        Row(
                          children: [
                            const Icon(
                              Icons.timer_outlined,
                              size: 15,
                              color: AppColors.faint,
                            ),
                            Gaps.w8,
                            Text(
                              'Due ${campaign.contentDueDays} days after '
                              'your visit',
                              style: AppText.caption,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Gaps.h24,
                  const SectionHeader('About this campaign'),
                  Gaps.h12,
                  Text(campaign.details, style: AppText.bodyMd),
                  if (campaign.requirements.isNotEmpty) ...[
                    Gaps.h24,
                    const SectionHeader('Requirements'),
                    Gaps.h12,
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final r in campaign.requirements)
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 2),
                                    child: Icon(
                                      Icons.check_rounded,
                                      size: 15,
                                      color: AppColors.success,
                                    ),
                                  ),
                                  Gaps.w8,
                                  Expanded(
                                    child:
                                        Text(r, style: AppText.bodySm),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  Gaps.h24,
                  const SectionHeader('The venue'),
                  Gaps.h12,
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          campaign.venue.about ?? '',
                          style: AppText.bodySm,
                        ),
                        const Divider(height: 24),
                        DetailRow(
                          icon: Icons.place_outlined,
                          label: 'Address',
                          value: campaign.venue.address,
                        ),
                        DetailRow(
                          icon: Icons.star_outline_rounded,
                          label: 'Venue rating',
                          value: '${campaign.venue.rating}',
                        ),
                        DetailRow(
                          icon: Icons.handshake_outlined,
                          label: 'Collabs run',
                          value: '${campaign.venue.collabs}',
                        ),
                      ],
                    ),
                  ),
                  Gaps.h32,
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(Insets.lg),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        campaign.isFull ? 'No spots left' : 'Applying is free',
                        style: AppText.label,
                      ),
                      Gaps.h4,
                      Text(
                        campaign.applicationDeadline == null
                            ? 'Open until filled'
                            : 'Closes ${Fmt.date(campaign.applicationDeadline!)}',
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
                Gaps.w16,
                AppButton(
                  label: campaign.isFull ? 'Full' : 'Apply',
                  size: AppButtonSize.lg,
                  trailingIcon: Icons.arrow_forward_rounded,
                  onPressed: campaign.isFull
                      ? null
                      : () => showApplySheet(context, campaign),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static IconData _iconFor(Deliverable d) => switch (d.type.name) {
        'reel' => Icons.movie_outlined,
        'story' => Icons.auto_stories_outlined,
        'post' => Icons.image_outlined,
        _ => Icons.videocam_outlined,
      };
}

class _Gallery extends StatelessWidget {
  const _Gallery({required this.campaign});
  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    final images =
        campaign.gallery.isEmpty ? [campaign.cover] : campaign.gallery;
    return PageView.builder(
      itemCount: images.length,
      itemBuilder: (_, i) => Stack(
        fit: StackFit.expand,
        children: [
          AppImage(images[i]),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x33000000), Colors.transparent],
                stops: [0, 0.35],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VenueRow extends StatelessWidget {
  const _VenueRow({required this.campaign});
  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Avatar(
          image: campaign.venue.logo,
          name: campaign.venue.name,
          size: 44,
          ring: true,
        ),
        Gaps.w12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(campaign.venue.name, style: AppText.h3),
              Gaps.h4,
              Text(
                '${campaign.venue.category} · ${campaign.venue.district}',
                style: AppText.caption,
              ),
            ],
          ),
        ),
        const Icon(Icons.star_rounded, size: 16, color: AppColors.primary),
        Gaps.w4,
        Text('${campaign.venue.rating}', style: AppText.label),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.icon,
    required this.tone,
    required this.fg,
    required this.text,
  });

  final IconData icon;
  final Color tone;
  final Color fg;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Insets.md),
      decoration: BoxDecoration(color: tone, borderRadius: Corners.rMd),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: fg),
          Gaps.w8,
          Expanded(
            child: Text(
              text,
              style: AppText.bodySm.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}
