import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

enum PillTone { lavender, amber, green, rose, dark, white, plain }

/// The small status capsule: "Invited", "Waiting for venue", "Barter".
class StatusPill extends StatelessWidget {
  const StatusPill(
    this.label, {
    super.key,
    this.tone = PillTone.lavender,
    this.icon,
  });

  final String label;
  final PillTone tone;
  final IconData? icon;

  static StatusPill campaignType(CampaignType type) => switch (type) {
        CampaignType.barter => StatusPill(type.label),
        CampaignType.paid => StatusPill(type.label, tone: PillTone.rose),
        CampaignType.hybrid => StatusPill(type.label, tone: PillTone.amber),
      };

  (Color, Color) get _colors => switch (tone) {
        PillTone.lavender => (AppColors.lavender, AppColors.accent),
        PillTone.amber => (AppColors.sand, AppColors.amberInk),
        PillTone.green => (AppColors.greenSoft, AppColors.green),
        PillTone.rose => (AppColors.roseSoft, AppColors.rose),
        PillTone.dark => (AppColors.ink, AppColors.white),
        PillTone.white => (AppColors.white, AppColors.ink),
        PillTone.plain => (AppColors.line, AppColors.body),
      };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: Corners.pill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            Gaps.w4,
          ],
          Text(label, style: AppText.pill.copyWith(color: fg)),
        ],
      ),
    );
  }
}

/// The amber circle carrying a count, on tabs and the inbox nav icon.
class CountBadge extends StatelessWidget {
  const CountBadge(this.count, {super.key, this.tone = PillTone.amber});

  final int count;
  final PillTone tone;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    final (bg, fg) = switch (tone) {
      PillTone.amber => (AppColors.amber, AppColors.ink),
      PillTone.lavender => (AppColors.lavender, AppColors.accent),
      _ => (AppColors.ink, AppColors.white),
    };
    return Container(
      constraints: const BoxConstraints(minWidth: 18),
      height: 18,
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(color: bg, borderRadius: Corners.pill),
      alignment: Alignment.center,
      child: Text(
        count > 99 ? '99+' : '$count',
        style: AppText.pill.copyWith(color: fg, height: 1),
      ),
    );
  }
}

/// Outlined capsule used for the Collabs tabs and Inbox filters.
class SegmentPill extends StatelessWidget {
  const SegmentPill({
    super.key,
    required this.label,
    required this.selected,
    this.count,
    this.onTap,
  });

  final String label;
  final bool selected;
  final int? count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.lavender : AppColors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: Corners.pill,
        side: BorderSide(
          color: selected ? AppColors.accent : AppColors.line2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppText.label.copyWith(
                  color: selected ? AppColors.accent : AppColors.ink,
                ),
              ),
              if (count != null && count! > 0) ...[
                Gaps.w8,
                CountBadge(
                  count!,
                  tone: selected ? PillTone.amber : PillTone.lavender,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Outlined choice capsule: dates, times, interests, filter options.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.badge,
    this.padding =
        const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
    this.radius = Corners.pill,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? badge;
  final EdgeInsetsGeometry padding;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    final pill = Material(
      color: selected ? AppColors.lavender : AppColors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected ? AppColors.accent : AppColors.line2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: padding,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppText.label.copyWith(
              color: selected ? AppColors.accent : AppColors.ink,
            ),
          ),
        ),
      ),
    );
    if (badge == null) return pill;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        pill,
        Positioned(right: -6, top: -8, child: badge!),
      ],
    );
  }
}

/// A read-only tag, as in the Interests card.
class TagPill extends StatelessWidget {
  const TagPill(this.label, {super.key, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.lavender,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(borderRadius: Corners.card),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Text(
            label,
            style: AppText.label.copyWith(color: AppColors.accent),
          ),
        ),
      ),
    );
  }
}
