import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/content_item.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../../widgets/badges.dart';
import '../../widgets/common.dart';
import '../bookings/booking_detail_screen.dart';

class ContentScreen extends StatelessWidget {
  const ContentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final items = state.content;
    final due = state.inProgress.where((b) => !b.deliverablesDone).toList();

    final views = items.fold<int>(0, (s, i) => s + i.views);
    final reach = items.fold<int>(0, (s, i) => s + i.reach);
    final interactions = items.fold<int>(0, (s, i) => s + i.interactions);
    final rate = views == 0 ? 0.0 : interactions * 100 / views;

    return Scaffold(
      backgroundColor: AppColors.page,
      appBar: AppBar(
        toolbarHeight: 62,
        title: const Padding(
          padding: EdgeInsets.only(left: 4),
          child: Text('Your content', style: AppText.h1),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.accent,
        onRefresh: state.refresh,
        child: ListView(
          padding: const EdgeInsets.all(Insets.page),
          children: [
            AppCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: StatTile(
                          value: Fmt.compact(views),
                          label: 'Views',
                          icon: Icons.visibility_outlined,
                        ),
                      ),
                      Expanded(
                        child: StatTile(
                          value: Fmt.compact(reach),
                          label: 'Reach',
                          icon: Icons.podcasts_outlined,
                        ),
                      ),
                      Expanded(
                        child: StatTile(
                          value: Fmt.percent(rate),
                          label: 'Engagement',
                          icon: Icons.favorite_outline,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    children: [
                      const Icon(
                        Icons.insights_outlined,
                        size: 15,
                        color: AppColors.faint,
                      ),
                      Gaps.w8,
                      Expanded(
                        child: Text(
                          'Across ${items.length} pieces you have delivered',
                          style: AppText.caption,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (due.isNotEmpty) ...[
              Gaps.h24,
              const SectionHeader(
                'Still to deliver',
                subtitle: 'Submit before the deadline to stay in good standing',
              ),
              Gaps.h12,
              for (final b in due)
                Padding(
                  padding: const EdgeInsets.only(bottom: Insets.sm),
                  child: AppCard(
                    padding: const EdgeInsets.all(Insets.md),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            BookingDetailScreen(bookingId: b.id),
                      ),
                    ),
                    child: Row(
                      children: [
                        AppImage(
                          b.campaign.cover,
                          width: 44,
                          height: 44,
                          radius: Corners.rSm,
                        ),
                        Gaps.w12,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                b.campaign.venue.name,
                                style: AppText.label,
                              ),
                              Gaps.h4,
                              Text(
                                '${b.deliverablesRequired - b.deliverablesSubmitted}'
                                ' left'
                                '${b.contentDueAt == null ? '' : ' · due ${Fmt.date(b.contentDueAt!)}'}',
                                style: AppText.caption,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.faint,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
            Gaps.h24,
            const SectionHeader('Delivered'),
            Gaps.h12,
            if (items.isEmpty)
              const EmptyState(
                icon: Icons.play_circle_outline,
                title: 'Nothing delivered yet',
                body: 'Content you submit for a collab is collected here, '
                    'with its performance.',
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.62,
                ),
                itemCount: items.length,
                itemBuilder: (_, i) => _ContentTile(item: items[i]),
              ),
            Gaps.h24,
          ],
        ),
      ),
    );
  }
}

class _ContentTile extends StatelessWidget {
  const _ContentTile({required this.item});
  final ContentItem item;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      clip: true,
      onTap: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => _ContentDetail(item: item),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppImage(item.thumbnail),
                Positioned(
                  left: 8,
                  top: 8,
                  child: AppBadge(item.type.label, dense: true),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Insets.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.venueName,
                  style: AppText.label.copyWith(fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
                Gaps.h4,
                Row(
                  children: [
                    const Icon(
                      Icons.visibility_outlined,
                      size: 12,
                      color: AppColors.faint,
                    ),
                    Gaps.w4,
                    Text(Fmt.compact(item.views), style: AppText.micro),
                    Gaps.w8,
                    const Icon(
                      Icons.favorite_outline,
                      size: 12,
                      color: AppColors.faint,
                    ),
                    Gaps.w4,
                    Text(Fmt.compact(item.likes), style: AppText.micro),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContentDetail extends StatelessWidget {
  const _ContentDetail({required this.item});
  final ContentItem item;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Insets.page,
          0,
          Insets.page,
          Insets.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AppImage(
                  item.thumbnail,
                  width: 56,
                  height: 70,
                  radius: Corners.rSm,
                ),
                Gaps.w12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.campaignName, style: AppText.h3),
                      Gaps.h4,
                      Text(
                        '${item.venueName} · ${item.type.label} on '
                        '${item.platform.label}',
                        style: AppText.caption,
                      ),
                      if (item.postedAt != null) ...[
                        Gaps.h4,
                        Text(
                          'Posted ${Fmt.relative(item.postedAt!)}',
                          style: AppText.micro,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 28),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    value: Fmt.compact(item.views),
                    label: 'Views',
                  ),
                ),
                Expanded(
                  child: StatTile(
                    value: Fmt.compact(item.reach),
                    label: 'Reach',
                  ),
                ),
                Expanded(
                  child: StatTile(
                    value: Fmt.percent(item.engagementRate),
                    label: 'Engagement',
                  ),
                ),
              ],
            ),
            Gaps.h20,
            AppCard(
              color: AppColors.soft,
              child: Column(
                children: [
                  DetailRow(
                    icon: Icons.favorite_outline,
                    label: 'Likes',
                    value: Fmt.number(item.likes),
                  ),
                  DetailRow(
                    icon: Icons.mode_comment_outlined,
                    label: 'Comments',
                    value: Fmt.number(item.comments),
                  ),
                  DetailRow(
                    icon: Icons.bookmark_border_rounded,
                    label: 'Saves',
                    value: Fmt.number(item.saves),
                  ),
                  DetailRow(
                    icon: Icons.ios_share_outlined,
                    label: 'Shares',
                    value: Fmt.number(item.shares),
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
