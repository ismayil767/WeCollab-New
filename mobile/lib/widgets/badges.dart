import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

enum BadgeTone { neutral, accent, warning, success, danger, info, dark }

class AppBadge extends StatelessWidget {
  const AppBadge(
    this.label, {
    super.key,
    this.tone = BadgeTone.neutral,
    this.icon,
    this.dense = false,
  });

  final String label;
  final BadgeTone tone;
  final IconData? icon;
  final bool dense;

  static AppBadge campaignType(CampaignType type) => switch (type) {
        CampaignType.paid => AppBadge(type.label, tone: BadgeTone.dark),
        CampaignType.hybrid => AppBadge(type.label, tone: BadgeTone.warning),
        CampaignType.barter => AppBadge(type.label, tone: BadgeTone.accent),
      };

  static AppBadge bookingStatus(BookingStatus status) => switch (status) {
        BookingStatus.applied =>
          AppBadge(status.label, tone: BadgeTone.warning),
        BookingStatus.upcoming => AppBadge(status.label, tone: BadgeTone.info),
        BookingStatus.inProgress =>
          AppBadge(status.label, tone: BadgeTone.accent),
        BookingStatus.completed =>
          AppBadge(status.label, tone: BadgeTone.success),
        BookingStatus.declined ||
        BookingStatus.cancelled ||
        BookingStatus.noShow =>
          AppBadge(status.label, tone: BadgeTone.danger),
        _ => AppBadge(status.label, tone: BadgeTone.neutral),
      };

  (Color, Color) get _colors => switch (tone) {
        BadgeTone.neutral => (AppColors.tint, AppColors.ink3),
        BadgeTone.accent => (AppColors.accentSoft, AppColors.accent),
        BadgeTone.warning => (AppColors.primarySoft, AppColors.primaryInk),
        BadgeTone.success => (AppColors.successSoft, AppColors.success),
        BadgeTone.danger => (AppColors.dangerSoft, AppColors.danger),
        BadgeTone.info => (AppColors.infoSoft, AppColors.info),
        BadgeTone.dark => (AppColors.ink, AppColors.white),
      };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colors;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 7 : 9,
        vertical: dense ? 3 : 5,
      ),
      decoration: BoxDecoration(color: bg, borderRadius: Corners.rPill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 11 : 12, color: fg),
            Gaps.w4,
          ],
          Text(
            label,
            style: AppText.micro.copyWith(
              fontSize: dense ? 11 : 11.5,
              fontWeight: FontWeight.w500,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

/// A small dot-and-count pill for the bottom bar.
class CountDot extends StatelessWidget {
  const CountDot(this.count, {super.key});
  final int count;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    return Container(
      constraints: const BoxConstraints(minWidth: 16),
      height: 16,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: const BoxDecoration(
        color: AppColors.danger,
        borderRadius: Corners.rPill,
      ),
      alignment: Alignment.center,
      child: Text(
        count > 9 ? '9+' : '$count',
        style: const TextStyle(
          fontFamily: kFontFamily,
          fontSize: 10,
          height: 1,
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
      ),
    );
  }
}
