import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/campaign.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../venue/venue_profile_screen.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import '../../widgets/pills.dart';
import '../apply/apply_flow_screen.dart';
import 'campaign_card.dart';

/// Pastel hero with a white sheet over it, then You get / You post /
/// Your visit / Requirements / The venue, and an Apply bar.
class CampaignDetailScreen extends StatefulWidget {
  const CampaignDetailScreen({super.key, required this.campaignId});

  final String campaignId;

  @override
  State<CampaignDetailScreen> createState() => _CampaignDetailScreenState();
}

class _CampaignDetailScreenState extends State<CampaignDetailScreen> {
  final _gallery = PageController();
  int _page = 0;

  @override
  void dispose() {
    _gallery.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final campaign = state.campaignById(widget.campaignId);
    if (campaign == null) {
      return const Scaffold(body: Center(child: Text('Campaign not found')));
    }

    final applied =
        state.bookings.any((b) => b.campaign.id == campaign.id);
    final images = campaign.gallery.isEmpty
        ? [campaign.cover]
        : campaign.gallery;

    return Scaffold(
      backgroundColor: AppColors.pastelFor(campaign.venue.name),
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.zero,
            children: [
              _Hero(
                campaign: campaign,
                images: images,
                controller: _gallery,
                page: _page,
                onPage: (i) => setState(() => _page = i),
              ),
              Transform.translate(
                offset: const Offset(0, -20),
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(
                    Layout.gutterWide,
                    24,
                    Layout.gutterWide,
                    140,
                  ),
                  child: _Body(campaign: campaign),
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _ApplyBar(campaign: campaign, applied: applied),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.campaign,
    required this.images,
    required this.controller,
    required this.page,
    required this.onPage,
  });

  final Campaign campaign;
  final List<String> images;
  final PageController controller;
  final int page;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return SizedBox(
      height: 330 + top,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: controller,
            itemCount: images.length,
            onPageChanged: onPage,
            itemBuilder: (_, i) => AppImage(
              images[i],
              fit: BoxFit.cover,
              placeholderSeed: campaign.venue.name,
            ),
          ),
          Positioned(
            left: Layout.gutterWide,
            right: Layout.gutterWide,
            top: top + 12,
            child: Row(
              children: [
                CircleButton(
                  icon: Icons.arrow_back_rounded,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const Spacer(),
                SaveHeart(campaignId: campaign.id, size: 40),
                Gaps.w10,
                CircleButton(
                  icon: Icons.more_horiz_rounded,
                  onPressed: () => _showMore(context),
                ),
              ],
            ),
          ),
          if (images.length > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: 36,
              child: PageDots(
                count: images.length,
                index: page,
                color: AppColors.white,
                inactive: AppColors.white.withValues(alpha: 0.45),
              ),
            ),
        ],
      ),
    );
  }

  void _showMore(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.share_outlined),
              title: const Text('Share campaign'),
              onTap: () => Navigator.of(context).pop(),
            ),
            ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: const Text('Report a problem'),
              onTap: () => Navigator.of(context).pop(),
            ),
            Gaps.h8,
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.campaign});

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    final v = campaign.venue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            StatusPill.campaignType(campaign.type),
            Gaps.w12,
            Text(campaign.spotsLabel, style: AppText.sub),
          ],
        ),
        Gaps.h12,
        Text(campaign.name, style: AppText.title),
        Gaps.h12,
        Text(campaign.details, style: AppText.body),
        const _Rule(),

        Text('You get', style: AppText.h2),
        Gaps.h8,
        IconFactRow(
          icon: Icons.card_giftcard_rounded,
          title: campaign.perk ?? campaign.offerSummary,
          subtitle: campaign.perkWorth,
        ),
        if (campaign.guestsAllowed > 1)
          IconFactRow(
            icon: Icons.person_outline_rounded,
            title: 'You + ${campaign.guestsAllowed - 1} guest',
            subtitle: campaign.guestNote,
          ),
        if (campaign.fee != null && campaign.fee! > 0)
          IconFactRow(
            icon: Icons.payments_outlined,
            title: '${campaign.fee} AZN fee',
            subtitle: 'Paid after your content is approved',
          ),
        const _Rule(),

        Text('You post', style: AppText.h2),
        Gaps.h8,
        for (final d in campaign.deliverables)
          SpecRow(
            label: '${d.platform.label} ${d.typeLabel}',
            value: '× ${d.count}',
          ),
        if (campaign.tagHandle != null)
          SpecRow(label: 'Tag', value: campaign.tagHandle),
        const _Rule(),

        Text('Your visit', style: AppText.h2),
        Gaps.h8,
        SpecRow(label: 'Days', value: campaign.daysLabel),
        SpecRow(
          label: 'Campaign runs',
          value: campaign.endDate == null
              ? 'Ongoing'
              : 'Until ${Fmt.date(campaign.endDate!)}',
        ),
        SpecRow(label: 'Book ahead', value: campaign.bookAheadLabel),
        if (campaign.venueNote != null) ...[
          Gaps.h16,
          NoteCard(
            eyebrow: 'Note from ${v.name}',
            body: campaign.venueNote!,
          ),
        ],
        const _Rule(),

        Text('Requirements', style: AppText.h2),
        Gaps.h8,
        IconFactRow(
          icon: Icons.cake_outlined,
          title: '${campaign.minAge} or older',
          subtitle: 'Venues can set an age limit',
        ),
        IconFactRow(
          icon: Icons.phone_iphone_rounded,
          title: 'Phone number',
          subtitle: "Shared with ${v.name} once you're booked",
        ),
        if (campaign.minFollowers > 0)
          IconFactRow(
            icon: Icons.group_outlined,
            title: '${Fmt.compact(campaign.minFollowers)}+ followers',
            subtitle: 'On the platform you post to',
          ),
        const _Rule(),

        Text('The venue', style: AppText.h2),
        Gaps.h12,
        InkWell(
          onTap: () => openVenue(context, v.id),
          child: Row(
          children: [
            Avatar(name: v.name, image: v.logo, size: 44),
            Gaps.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(v.name, style: AppText.bodyStrong),
                  Gaps.h2,
                  Text(
                    '${v.category} · ${v.collabs} collabs on WeCollab',
                    style: AppText.sub,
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
        Gaps.h16,
        Container(
          height: 140,
          decoration: const BoxDecoration(
            color: Color(0xFFDCE6F2),
            borderRadius: Corners.card,
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.place_outlined,
            size: 28,
            color: Color(0xFF2A5DB0),
          ),
        ),
        Gaps.h12,
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(v.name, style: AppText.bodyStrong),
                  Gaps.h2,
                  Text(
                    '${v.address} · ${v.distanceLabel}',
                    style: AppText.sub,
                  ),
                  Gaps.h2,
                  Text(
                    v.hoursLabel,
                    style: AppText.sub.copyWith(
                      color: v.openToday ? AppColors.green : AppColors.body,
                    ),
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
      ],
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Divider(height: 1),
      );
}

class _ApplyBar extends StatelessWidget {
  const _ApplyBar({required this.campaign, required this.applied});

  final Campaign campaign;
  final bool applied;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      padding: const EdgeInsets.fromLTRB(
        Layout.gutterWide,
        14,
        Layout.gutterWide,
        14,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  applied
                      ? Icons.schedule_rounded
                      : Icons.check_rounded,
                  size: 16,
                  color: applied ? AppColors.body : AppColors.green,
                ),
                Gaps.w6,
                Text(
                  applied
                      ? 'You have already applied'
                      : 'You meet all the requirements',
                  style: AppText.label.copyWith(
                    color: applied ? AppColors.body : AppColors.green,
                  ),
                ),
              ],
            ),
            Gaps.h12,
            AppButton(
              label: applied
                  ? 'Applied'
                  : campaign.isFull
                      ? 'Full'
                      : 'Apply',
              onPressed: applied || campaign.isFull
                  ? null
                  : () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ApplyFlowScreen(campaign: campaign),
                        ),
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
