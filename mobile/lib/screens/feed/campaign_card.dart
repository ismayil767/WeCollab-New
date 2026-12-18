import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/campaign.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/common.dart';
import '../../widgets/pills.dart';
import 'campaign_detail_screen.dart';

/// The rail card: pastel media with a type pill, a save heart and a dark
/// "spots left" pill, then title, venue and deliverables beneath it.
class CampaignCard extends StatelessWidget {
  const CampaignCard({
    super.key,
    required this.campaign,
    this.width = 240,
  });

  final Campaign campaign;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CampaignDetailScreen(campaignId: campaign.id),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Media(campaign: campaign, width: width),
            Gaps.h12,
            Text(
              campaign.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.h4,
            ),
            Gaps.h4,
            Text(
              campaign.venue.metaLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.sub,
            ),
            Gaps.h2,
            Text(
              campaign.heroLine,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.sub,
            ),
          ],
        ),
      ),
    );
  }
}

class _Media extends StatelessWidget {
  const _Media({required this.campaign, required this.width});

  final Campaign campaign;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: width * 0.72,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: Corners.hero,
            child: Container(
              color: AppColors.pastelFor(campaign.venue.name),
              child: AppImage(
                campaign.cover,
                fit: BoxFit.cover,
                placeholderSeed: campaign.venue.name,
              ),
            ),
          ),
          Positioned(
            left: 12,
            top: 12,
            child: StatusPill(campaign.type.label, tone: PillTone.white),
          ),
          Positioned(
            right: 12,
            top: 12,
            child: SaveHeart(campaignId: campaign.id),
          ),
          if (!campaign.isFull)
            Positioned(
              left: 12,
              bottom: 12,
              child: StatusPill(campaign.spotsShort, tone: PillTone.dark),
            ),
        ],
      ),
    );
  }
}

/// The white circle heart that toggles a saved campaign.
class SaveHeart extends StatelessWidget {
  const SaveHeart({super.key, required this.campaignId, this.size = 34});

  final String campaignId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final saved =
        context.select<AppState, bool>((s) => s.isSaved(campaignId));
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.read<AppState>().toggleSaved(campaignId),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: size * 0.5,
            color: saved ? AppColors.rose : AppColors.ink,
          ),
        ),
      ),
    );
  }
}
