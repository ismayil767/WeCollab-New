import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/mock_data.dart';
import '../../models/campaign.dart';
import '../../models/enums.dart';
import '../../models/venue.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import '../../widgets/pills.dart';
import 'campaign_card.dart';
import 'campaign_detail_screen.dart';
import 'filters_sheet.dart';
import 'results_screen.dart';

/// The Explore tab: search, category tiles, a hero carousel and the rails.
class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final _search = TextEditingController();
  final _hero = PageController(viewportFraction: 1);
  int _heroIndex = 0;

  @override
  void dispose() {
    _search.dispose();
    _hero.dispose();
    super.dispose();
  }

  void _openResults(String title, List<Campaign> items) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ResultsScreen(title: title, campaigns: items),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final all = state.campaigns;

    if (state.status == Loading.busy && all.isEmpty) {
      return const SafeArea(child: LoadingView());
    }

    final hero = all.take(5).toList();
    final nearYou = [...all]..sort(
        (a, b) => (a.venue.distanceKm ?? 99)
            .compareTo(b.venue.distanceKm ?? 99),
      );
    final newThisWeek = [...all]..sort(
        (a, b) => (b.postedAt ?? DateTime(0))
            .compareTo(a.postedAt ?? DateTime(0)),
      );
    final paid = all.where((c) => c.type != CampaignType.barter).toList();

    return Container(
      color: AppColors.white,
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => context.read<AppState>().refresh(),
          color: AppColors.accent,
          child: ListView(
            padding: const EdgeInsets.only(bottom: Layout.navClearance),
            children: [
              const _TopBar(),
              Gaps.h12,
              _SearchField(
                controller: _search,
                onChanged: (q) => context.read<AppState>().search(q),
              ),
              Gaps.h16,
              _CategoryRow(
                onFilters: () => showFiltersSheet(context),
                onSaved: () => _openResults(
                  'Saved',
                  context.read<AppState>().savedCampaigns,
                ),
                onPick: (label) => _openResults(
                  label,
                  all
                      .where((c) =>
                          c.venue.category.toLowerCase().contains(
                                label.toLowerCase().replaceAll('s', ''),
                              ) ||
                          c.name.toLowerCase().contains(label.toLowerCase()))
                      .toList(),
                ),
              ),
              Gaps.h20,
              if (hero.isNotEmpty) ...[
                SizedBox(
                  height: 210,
                  child: PageView.builder(
                    controller: _hero,
                    itemCount: hero.length,
                    onPageChanged: (i) => setState(() => _heroIndex = i),
                    itemBuilder: (_, i) => Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Layout.gutter,
                      ),
                      child: _HeroCard(campaign: hero[i]),
                    ),
                  ),
                ),
                Gaps.h12,
                PageDots(count: hero.length, index: _heroIndex),
              ],
              Gaps.h28,
              _Rail(
                title: 'Near you',
                campaigns: nearYou,
                onSeeAll: () => _openResults('Near you', nearYou),
              ),
              Gaps.h28,
              _Rail(
                title: 'New this week',
                campaigns: newThisWeek,
                onSeeAll: () => _openResults('New this week', newThisWeek),
              ),
              Gaps.h28,
              _VenueRail(venues: mockVenues, campaigns: all),
              if (paid.isNotEmpty) ...[
                Gaps.h28,
                _Rail(
                  title: 'Paid collabs',
                  campaigns: paid,
                  onSeeAll: () => _openResults('Paid collabs', paid),
                ),
              ],
              Gaps.h20,
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final creator = context.select<AppState, String>(
      (s) => s.creator?.name ?? 'WeCollab',
    );
    final unread = context.select<AppState, int>((s) => s.unreadCount);

    return Padding(
      padding: const EdgeInsets.fromLTRB(Layout.gutter, 8, Layout.gutter, 0),
      child: Row(
        children: [
          Avatar(name: creator, size: 40, ring: true),
          Expanded(
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('WeCollab', style: AppText.h1),
                  Padding(
                    padding: const EdgeInsets.only(left: 3, bottom: 6),
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.amber,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          CircleButton(
            icon: Icons.notifications_none_rounded,
            border: AppColors.line2,
            badge: unread > 0 ? CountBadge(unread) : null,
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Layout.gutter),
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: Corners.pill,
          border: Border.all(color: AppColors.line2),
        ),
        child: Row(
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 16, right: 10),
              child: Icon(Icons.search_rounded,
                  size: 20, color: AppColors.body),
            ),
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                textInputAction: TextInputAction.search,
                style: AppText.body.copyWith(color: AppColors.ink),
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText: 'Search venues or campaigns...',
                  hintStyle: AppText.body.copyWith(color: AppColors.faint),
                ),
              ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (_, value, __) => value.text.isEmpty
                  ? Gaps.w16
                  : IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      color: AppColors.body,
                      onPressed: () {
                        controller.clear();
                        onChanged('');
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.onFilters,
    required this.onSaved,
    required this.onPick,
  });

  final VoidCallback onFilters;
  final VoidCallback onSaved;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final active = context.select<AppState, int>((s) => s.activeFilterCount);

    final tiles = <Widget>[
      _CategoryTile(
        icon: Icons.tune_rounded,
        label: 'Filters',
        tint: AppColors.lavenderDeep,
        iconColor: AppColors.accent,
        badge: active,
        onTap: onFilters,
      ),
      _CategoryTile(
        icon: Icons.favorite_border_rounded,
        label: 'Saved',
        tint: AppColors.roseSoft,
        iconColor: AppColors.rose,
        onTap: onSaved,
      ),
      for (var i = 0; i < kQuickFilters.length; i++)
        _CategoryTile(
          icon: _quickIcons[i % _quickIcons.length],
          label: kQuickFilters[i],
          tint: AppColors.pastels[(i + 4) % AppColors.pastels.length],
          iconColor: AppColors.ink,
          onTap: () => onPick(kQuickFilters[i]),
        ),
    ];

    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Layout.gutter),
        itemCount: tiles.length,
        separatorBuilder: (_, __) => Gaps.w12,
        itemBuilder: (_, i) => tiles[i],
      ),
    );
  }
}

const _quickIcons = [
  Icons.restaurant_rounded,
  Icons.brunch_dining_rounded,
  Icons.local_bar_rounded,
  Icons.local_cafe_rounded,
  Icons.spa_rounded,
];

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.icon,
    required this.label,
    required this.tint,
    required this.iconColor,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final Color tint;
  final Color iconColor;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 78,
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Material(
                color: tint,
                clipBehavior: Clip.antiAlias,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(18)),
                ),
                child: InkWell(
                  onTap: onTap,
                  child: SizedBox(
                    width: 78,
                    height: 72,
                    child: Icon(icon, size: 26, color: iconColor),
                  ),
                ),
              ),
              if (badge > 0)
                Positioned(right: -4, top: -4, child: CountBadge(badge)),
            ],
          ),
          Gaps.h8,
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.small.copyWith(color: AppColors.ink),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.campaign});

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CampaignDetailScreen(campaignId: campaign.id),
        ),
      ),
      child: ClipRRect(
        borderRadius: Corners.hero,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: AppColors.pastelFor(campaign.name)),
            AppImage(
              campaign.cover,
              fit: BoxFit.cover,
              placeholderSeed: campaign.name,
            ),
            // A scrim so white type stays readable over any photo.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.ink.withValues(alpha: 0.18),
                    AppColors.ink.withValues(alpha: 0.72),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 16,
              top: 16,
              child: StatusPill(campaign.type.label, tone: PillTone.white),
            ),
            Positioned(
              right: 16,
              top: 16,
              child: SaveHeart(campaignId: campaign.id, size: 38),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    campaign.venue.shortLabel,
                    style: AppText.sub.copyWith(
                      color: AppColors.white.withValues(alpha: 0.82),
                    ),
                  ),
                  Gaps.h6,
                  Text(
                    campaign.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.h1.copyWith(color: AppColors.white),
                  ),
                  Gaps.h6,
                  Text(
                    campaign.heroLine,
                    style: AppText.body.copyWith(
                      color: AppColors.white.withValues(alpha: 0.9),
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

class _Rail extends StatelessWidget {
  const _Rail({
    required this.title,
    required this.campaigns,
    required this.onSeeAll,
  });

  final String title;
  final List<Campaign> campaigns;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    if (campaigns.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RailHeading(title, onSeeAll: onSeeAll),
        Gaps.h16,
        SizedBox(
          height: 262,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Layout.gutter),
            itemCount: campaigns.length,
            separatorBuilder: (_, __) => Gaps.w12,
            itemBuilder: (_, i) => CampaignCard(campaign: campaigns[i]),
          ),
        ),
      ],
    );
  }
}

class _VenueRail extends StatelessWidget {
  const _VenueRail({required this.venues, required this.campaigns});

  final List<Venue> venues;
  final List<Campaign> campaigns;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RailHeading('Venues on WeCollab', onSeeAll: () {}),
        Gaps.h16,
        SizedBox(
          height: 124,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Layout.gutter),
            itemCount: venues.length,
            separatorBuilder: (_, __) => Gaps.w16,
            itemBuilder: (_, i) {
              final v = venues[i];
              final count =
                  campaigns.where((c) => c.venue.id == v.id).length;
              return SizedBox(
                width: 78,
                child: Column(
                  children: [
                    Avatar(name: v.name, image: v.logo, size: 70, ring: true),
                    Gaps.h8,
                    Text(
                      v.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.smallStrong,
                    ),
                    Text(
                      '$count campaign${count == 1 ? '' : 's'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.micro.copyWith(color: AppColors.body),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
