import 'package:flutter/material.dart';

import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';
import 'buttons.dart';

/// A bordered white surface, the app's workhorse container.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Insets.lg),
    this.onTap,
    this.color = AppColors.white,
    this.border = AppColors.line,
    this.radius = Corners.rLg,
    this.clip = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color color;
  final Color? border;
  final BorderRadius radius;
  final bool clip;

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

/// Section title with an optional action on the right.
class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    super.key,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.h3),
              if (subtitle != null) ...[
                Gaps.h4,
                Text(subtitle!, style: AppText.caption),
              ],
            ],
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: AppColors.accent,
            ),
            child: Text(
              actionLabel!,
              style: AppText.label.copyWith(color: AppColors.accent),
            ),
          ),
      ],
    );
  }
}

/// Asset-backed image with a tinted placeholder while it decodes.
class AppImage extends StatelessWidget {
  const AppImage(
    this.path, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.radius,
  });

  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? radius;

  @override
  Widget build(BuildContext context) {
    final isNetwork = path.startsWith('http');
    final image = isNetwork
        ? Image.network(
            path,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (_, __, ___) => _fallback,
          )
        : Image.asset(
            path,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (_, __, ___) => _fallback,
          );
    if (radius == null) return image;
    return ClipRRect(borderRadius: radius!, child: image);
  }

  Widget get _fallback => Container(
        width: width,
        height: height,
        color: AppColors.tint,
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_outlined,
          color: AppColors.faint,
          size: 22,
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
        .take(2)
        .map((w) => w.isEmpty ? '' : w[0].toUpperCase())
        .join();

    final inner = ClipOval(
      child: image == null || image!.isEmpty
          ? Container(
              width: size,
              height: size,
              color: AppColors.accentSoft,
              alignment: Alignment.center,
              child: Text(
                initials,
                style: AppText.label.copyWith(
                  color: AppColors.accent,
                  fontSize: size * 0.36,
                ),
              ),
            )
          : AppImage(image!, width: size, height: size),
    );

    if (!ring) return inner;
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.line2),
      ),
      child: inner,
    );
  }
}

/// A single number with a caption underneath.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.tone,
  });

  final String value;
  final String label;
  final IconData? icon;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: tone ?? AppColors.faint),
              Gaps.w4,
            ],
            Text(
              value,
              style: AppText.stat.copyWith(color: tone ?? AppColors.ink),
            ),
          ],
        ),
        Gaps.h4,
        Text(label, style: AppText.caption),
      ],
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
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppColors.tint,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.accent, size: 24),
            ),
            Gaps.h16,
            Text(title, style: AppText.h3, textAlign: TextAlign.center),
            Gaps.h6,
            Text(body, style: AppText.bodySm, textAlign: TextAlign.center),
            if (actionLabel != null) ...[
              Gaps.h20,
              AppButton(
                label: actionLabel!,
                onPressed: onAction,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.sm,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Key/value row used in detail sheets.
class DetailRow extends StatelessWidget {
  const DetailRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.valueWidget,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Widget? valueWidget;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(icon, size: 16, color: AppColors.faint),
            ),
            Gaps.w12,
          ],
          Expanded(child: Text(label, style: AppText.bodySm)),
          Gaps.w12,
          Flexible(
            child: valueWidget ??
                Text(
                  value,
                  textAlign: TextAlign.right,
                  style: AppText.label,
                ),
          ),
        ],
      ),
    );
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.label});
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.2),
          ),
          if (label != null) ...[Gaps.h12, Text(label!, style: AppText.caption)],
        ],
      ),
    );
  }
}
