import 'package:flutter/material.dart';

import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';
import 'buttons.dart';

/// A white card on the tinted page: 370 wide, r16, 20px padding.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Layout.cardPadding),
    this.onTap,
    this.color = AppColors.white,
    this.radius = Corners.card,
    this.clip = false,
    this.border,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color color;
  final BorderRadius radius;
  final bool clip;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: border == null ? BorderSide.none : BorderSide(color: border!),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// "Accounts" + "Manage" — a card heading with an optional purple action.
class CardHeading extends StatelessWidget {
  const CardHeading(
    this.title, {
    super.key,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: Text(title, style: AppText.h3)),
        if (actionLabel != null)
          LinkButton(label: actionLabel!, onPressed: onAction),
      ],
    );
  }
}

/// "Near you" + a lavender "See all" capsule — the feed rail heading.
class RailHeading extends StatelessWidget {
  const RailHeading(this.title, {super.key, this.onSeeAll});

  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Layout.gutter),
      child: Row(
        children: [
          Expanded(child: Text(title, style: AppText.h1)),
          if (onSeeAll != null) SeeAllButton(onPressed: onSeeAll),
        ],
      ),
    );
  }
}

/// Image with a pastel placeholder, so a missing asset still looks designed.
class AppImage extends StatelessWidget {
  const AppImage(
    this.path, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.radius,
    this.placeholderSeed,
  });

  final String? path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? radius;
  final String? placeholderSeed;

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (path == null || path!.isEmpty) {
      child = _placeholder;
    } else if (path!.startsWith('http')) {
      child = Image.network(
        path!,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _placeholder,
      );
    } else {
      child = Image.asset(
        path!,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _placeholder,
      );
    }
    if (radius == null) return child;
    return ClipRRect(borderRadius: radius!, child: child);
  }

  Widget get _placeholder => Container(
        width: width,
        height: height,
        color: AppColors.pastelFor(placeholderSeed ?? path ?? 'wecollab'),
        alignment: Alignment.center,
        child: Icon(
          Icons.image_outlined,
          color: AppColors.ink.withValues(alpha: 0.35),
          size: 24,
        ),
      );
}

class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    this.image,
    required this.name,
    this.size = 40,
    this.ring = false,
  });

  final String? image;
  final String name;
  final double size;
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    final inner = ClipOval(
      child: image == null || image!.isEmpty
          ? Container(
              width: size,
              height: size,
              color: AppColors.pastelFor(name),
              alignment: Alignment.center,
              child: Text(
                initials,
                style: AppText.label.copyWith(
                  fontSize: size * 0.34,
                  height: 1,
                  color: AppColors.ink.withValues(alpha: 0.72),
                ),
              ),
            )
          : AppImage(image, width: size, height: size, placeholderSeed: name),
    );

    if (!ring) return inner;
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.white,
      ),
      foregroundDecoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.line),
      ),
      child: inner,
    );
  }
}

/// Label left, value right — "Days / Any day", "Instagram Reel / x 1".
class SpecRow extends StatelessWidget {
  const SpecRow({
    super.key,
    required this.label,
    this.value,
    this.valueWidget,
    this.padding = const EdgeInsets.symmetric(vertical: 8),
  });

  final String label;
  final String? value;
  final Widget? valueWidget;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: AppText.body)),
          Gaps.w16,
          Flexible(
            child: valueWidget ??
                Text(
                  value ?? '',
                  textAlign: TextAlign.right,
                  style: AppText.bodyStrong,
                ),
          ),
        ],
      ),
    );
  }
}

/// Lavender icon tile + title + subtitle — "You get" and "Requirements".
class IconFactRow extends StatelessWidget {
  const IconFactRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.tint = AppColors.lavender,
    this.iconColor = AppColors.accent,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Color tint;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: tint, borderRadius: Corners.tile),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          Gaps.w12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.bodyStrong),
                if (subtitle != null) ...[
                  Gaps.h2,
                  Text(subtitle!, style: AppText.sub),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Uppercase eyebrow over a quiet lavender note, as on Campaign detail.
class NoteCard extends StatelessWidget {
  const NoteCard({super.key, required this.eyebrow, required this.body});

  final String eyebrow;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.lavender,
        borderRadius: Corners.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(eyebrow.toUpperCase(), style: AppText.eyebrow),
          Gaps.h8,
          Text(body, style: AppText.body.copyWith(color: AppColors.ink)),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(40, 40, 40, 80),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.lavender,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.accent, size: 26),
            ),
            Gaps.h20,
            Text(title, style: AppText.h3, textAlign: TextAlign.center),
            Gaps.h8,
            Text(body, style: AppText.body, textAlign: TextAlign.center),
            if (actionLabel != null) ...[
              Gaps.h20,
              AppButton(
                label: actionLabel!,
                onPressed: onAction,
                variant: AppButtonVariant.quiet,
                block: false,
                height: 44,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2.2),
        ),
      );
}

/// Carousel dots: the active one is a short bar.
class PageDots extends StatelessWidget {
  const PageDots({
    super.key,
    required this.count,
    required this.index,
    this.color = AppColors.accent,
    this.inactive = AppColors.line2,
  });

  final int count;
  final int index;
  final Color color;
  final Color inactive;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 18 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == index ? color : inactive,
              borderRadius: const BorderRadius.all(Radius.circular(3)),
            ),
          ),
      ],
    );
  }
}

/// A screen header: white circle back button, centred title, optional action.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    this.title,
    this.onBack,
    this.action,
    this.background = Colors.transparent,
  });

  final String? title;
  final VoidCallback? onBack;
  final Widget? action;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: background,
      padding: const EdgeInsets.fromLTRB(
        Layout.gutter,
        8,
        Layout.gutter,
        8,
      ),
      child: SizedBox(
        height: 40,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (title != null) Text(title!, style: AppText.h5),
            Align(
              alignment: Alignment.centerLeft,
              child: CircleButton(
                icon: Icons.arrow_back_rounded,
                onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              ),
            ),
            if (action != null)
              Align(alignment: Alignment.centerRight, child: action!),
          ],
        ),
      ),
    );
  }
}
