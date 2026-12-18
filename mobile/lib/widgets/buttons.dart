import 'package:flutter/material.dart';

import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

enum AppButtonVariant { primary, secondary, quiet, danger }

/// Amber primary (48 tall, r12), as on the Apply and Campaign bars.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.block = true,
    this.loading = false,
    this.height = 48,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool block;
  final bool loading;
  final double height;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || loading;

    final (bg, fg, border) = switch (variant) {
      AppButtonVariant.primary => (AppColors.amber, AppColors.ink, null),
      AppButtonVariant.secondary => (
          AppColors.white,
          AppColors.ink,
          AppColors.line2,
        ),
      AppButtonVariant.quiet => (AppColors.lavender, AppColors.accent, null),
      AppButtonVariant.danger => (AppColors.white, AppColors.rose, AppColors.line2),
    };

    return Opacity(
      opacity: disabled && !loading ? 0.5 : 1,
      child: SizedBox(
        width: block ? double.infinity : null,
        height: height,
        child: Material(
          color: bg,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: Corners.button,
            side: border == null
                ? BorderSide.none
                : BorderSide(color: border),
          ),
          child: InkWell(
            onTap: disabled ? null : onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                mainAxisSize: block ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (loading) ...[
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: fg,
                      ),
                    ),
                    Gaps.w8,
                  ] else if (icon != null) ...[
                    Icon(icon, size: 18, color: fg),
                    Gaps.w8,
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodyStrong.copyWith(color: fg),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The white 40x40 circle used for back, heart and overflow on media headers.
class CircleButton extends StatelessWidget {
  const CircleButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = 40,
    this.background = AppColors.white,
    this.color = AppColors.ink,
    this.border,
    this.badge,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final Color background;
  final Color color;
  final Color? border;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final button = SizedBox(
      width: size,
      height: size,
      child: Material(
        color: background,
        shape: CircleBorder(
          side: border == null ? BorderSide.none : BorderSide(color: border!),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Icon(icon, size: size * 0.45, color: color),
        ),
      ),
    );
    if (badge == null) return button;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        Positioned(right: -2, top: -2, child: badge!),
      ],
    );
  }
}

/// A purple text action, as in "See all", "Manage", "Edit".
class LinkButton extends StatelessWidget {
  const LinkButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: Corners.pill,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Text(
          label,
          style: AppText.label.copyWith(color: AppColors.accent),
        ),
      ),
    );
  }
}

/// The lavender capsule "See all" button on the feed rails.
class SeeAllButton extends StatelessWidget {
  const SeeAllButton({super.key, this.label = 'See all', this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.lavender,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(borderRadius: Corners.pill),
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Text(
            label,
            style: AppText.label.copyWith(color: AppColors.accent),
          ),
        ),
      ),
    );
  }
}
