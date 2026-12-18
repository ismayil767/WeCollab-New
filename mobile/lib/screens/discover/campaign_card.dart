import 'package:flutter/material.dart';

import '../../models/campaign.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../../widgets/badges.dart';
import '../../widgets/common.dart';

/// The card the whole Discover feed is built from.
class CampaignCard extends StatelessWidget {
  const CampaignCard({
    super.key,
    required this.campaign,
    required this.onTap,
    this.isMatch = false,
  });

  final Campaign campaign;
  final VoidCallback onTap;
  final bool isMatch;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      clip: true,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AppImage(
                campaign.cover,
                height: 168,
                width: double.infinity,
              ),
              Positioned(
                left: Insets.md,
                top: Insets.md,
                child: Row(
                  children: [
                    if (isMatch) ...[
                      const AppBadge(
                        'You\u2019re a match',
                        tone: BadgeTone.success,
                        icon: Icons.check_circle_outline,
                      ),
                      Gaps.w6,
                    ],
                    AppBadge.campaignType(campaign.type),
                  ],
                ),
              ),
              if (campaign.applicationDeadline != null)
                Positioned(
                  right: Insets.md,
                  top: Insets.md,
                  child: _Pill(
                    Fmt.countdown(campaign.applicationDeadline!),
                    icon: Icons.schedule,
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(Insets.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Avatar(
                      image: campaign.venue.logo,
                      name: campaign.venue.name,
                      size: 20,
                    ),
                    Gaps.w8,
                    Expanded(
                      child: Text(
                        campaign.venue.shortLabel,
                        style: AppText.caption,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                Gaps.h8,
                Text(
                  campaign.name,
                  style: AppText.h3,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Gaps.h6,
                Text(
                  campaign.exchangeLabel,
                  style: AppText.bodySm,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Gaps.h12,
                Row(
                  children: [
                    Icon(
                      campaign.isFull
                          ? Icons.block
                          : Icons.people_alt_outlined,
                      size: 14,
                      color: campaign.isFull
                          ? AppColors.danger
                          : AppColors.faint,
                    ),
                    Gaps.w6,
                    Text(
                      campaign.isFull
                          ? 'Full'
                          : '${campaign.spotsLeft} '
                              '${campaign.spotsLeft == 1 ? 'spot' : 'spots'} left',
                      style: AppText.caption.copyWith(
                        color: campaign.isFull
                            ? AppColors.danger
                            : AppColors.muted,
                      ),
                    ),
                    if (campaign.fee != null) ...[
                      Gaps.w12,
                      const Icon(
                        Icons.payments_outlined,
                        size: 14,
                        color: AppColors.faint,
                      ),
                      Gaps.w6,
                      Text(
                        '${Fmt.money(campaign.fee!)} fee',
                        style: AppText.caption,
                      ),
                    ],
                    const Spacer(),
                    if (campaign.minFollowers > 0)
                      Text(
                        '${Fmt.compact(campaign.minFollowers)}+ followers',
                        style: AppText.micro,
                      ),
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

class _Pill extends StatelessWidget {
  const _Pill(this.label, {this.icon});
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.ink.withValues(alpha: 0.72),
        borderRadius: Corners.rPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: AppColors.white),
            Gaps.w4,
          ],
          Text(
            label,
            style: AppText.micro.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
