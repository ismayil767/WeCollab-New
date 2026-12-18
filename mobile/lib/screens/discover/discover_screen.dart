import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/mock_data.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/badges.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import '../../widgets/inputs.dart';
import '../notifications_screen.dart';
import 'campaign_card.dart';
import 'campaign_detail_screen.dart';
import 'filters_sheet.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final creator = state.creator;
    final campaigns = state.campaigns;
    final needsYou = state.needsYou;

    return Scaffold(
      backgroundColor: AppColors.page,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.accent,
          onRefresh: state.refresh,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Insets.page,
                    Insets.lg,
                    Insets.page,
                    0,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hi ${creator?.firstName ?? 'there'}',
                              style: AppText.caption,
                            ),
                            Gaps.h4,
                            const Text('Campaigns for you', style: AppText.h1),
                          ],
                        ),
                      ),
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          AppIconButton(
                            icon: Icons.notifications_none_rounded,
                            background: AppColors.white,
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const NotificationsScreen(),
                              ),
                            ),
                          ),
                          if (state.unreadCount > 0)
                            Positioned(
                              right: 4,
                              top: 4,
                              child: CountDot(state.unreadCount),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Insets.page,
                    Insets.lg,
                    Insets.page,
                    Insets.md,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _search,
                          hintText: 'Search venues and offers',
                          prefixIcon: Icons.search,
                          onChanged: state.search,
                        ),
                      ),
                      Gaps.w8,
                      _FilterButton(
                        count: state.activeFilterCount,
                        onTap: () => showFiltersSheet(context),
                      ),
                    ],
                  ),
                ),
              ),
              if (needsYou.isNotEmpty)
                SliverToBoxAdapter(
                  child: _NeedsYouStrip(count: needsYou.length),
                ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Insets.page,
                    Insets.sm,
                    Insets.page,
                    Insets.sm,
                  ),
                  child: _QuickCategories(state: state),
                ),
              ),
              if (campaigns.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.travel_explore_outlined,
                    title: 'Nothing matches that',
                    body: state.activeFilterCount > 0
                        ? 'Try widening your filters — new offers land every week.'
                        : 'You have applied to everything that is open. '
                            'Check back in a day or two.',
                    actionLabel: state.activeFilterCount > 0
                        ? 'Clear filters'
                        : null,
                    onAction: state.clearFilters,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    Insets.page,
                    Insets.sm,
                    Insets.page,
                    Insets.xxl,
                  ),
                  sliver: SliverList.separated(
                    itemCount: campaigns.length,
                    separatorBuilder: (_, __) => Gaps.h16,
                    itemBuilder: (context, i) {
                      final c = campaigns[i];
                      return CampaignCard(
                        campaign: c,
                        isMatch: (creator?.followers ?? 0) >= c.minFollowers &&
                            c.matchScore >= 80,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                CampaignDetailScreen(campaign: c),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.count, required this.onTap});
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = count > 0;
    return Material(
      color: active ? AppColors.ink : AppColors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: Corners.rMd,
        side: BorderSide(color: active ? AppColors.ink : AppColors.line),
      ),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 50,
          width: 52,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.tune_rounded,
                size: 20,
                color: active ? AppColors.white : AppColors.ink3,
              ),
              if (active)
                Positioned(right: 8, top: 10, child: CountDot(count)),
            ],
          ),
        ),
      ),
    );
  }
}

class _NeedsYouStrip extends StatelessWidget {
  const _NeedsYouStrip({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.page, 0, Insets.page, Insets.sm),
      child: AppCard(
        color: AppColors.primarySoft,
        border: const Color(0xFFF2DFB4),
        padding: const EdgeInsets.symmetric(
          horizontal: Insets.lg,
          vertical: Insets.md,
        ),
        child: Row(
          children: [
            const Icon(
              Icons.notifications_active_outlined,
              size: 18,
              color: AppColors.primaryInk,
            ),
            Gaps.w12,
            Expanded(
              child: Text(
                count == 1
                    ? '1 collab is waiting on you'
                    : '$count collabs are waiting on you',
                style: AppText.label.copyWith(color: AppColors.primaryInk),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.primaryInk,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickCategories extends StatelessWidget {
  const _QuickCategories({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: kCategories.length + 1,
        separatorBuilder: (_, __) => Gaps.w8,
        itemBuilder: (context, i) {
          if (i == 0) {
            return AppChip(
              label: 'All',
              selected: state.categoryFilter.isEmpty,
              onTap: () => state.setFilters(categories: {}),
            );
          }
          final cat = kCategories[i - 1];
          final selected = state.categoryFilter.contains(cat);
          return AppChip(
            label: cat,
            selected: selected,
            onTap: () {
              final next = {...state.categoryFilter};
              if (selected) {
                next.remove(cat);
              } else {
                next.add(cat);
              }
              state.setFilters(categories: next);
            },
          );
        },
      ),
    );
  }
}
