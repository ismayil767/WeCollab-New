import 'package:flutter/material.dart';

import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

enum AppButtonVariant { primary, secondary, ghost, dark, danger }

enum AppButtonSize { sm, md, lg }

/// Mirrors the web `Button` component: amber primary, white-bordered
/// secondary, tinted ghost, ink dark.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.icon,
    this.trailingIcon,
    this.block = false,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool block;
  final bool loading;

  double get _height => switch (size) {
        AppButtonSize.sm => 36,
        AppButtonSize.md => 46,
        AppButtonSize.lg => 54,
      };

  double get _fontSize => switch (size) {
        AppButtonSize.sm => 13,
        AppButtonSize.md => 15,
        AppButtonSize.lg => 16,
      };

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || loading;

    final (bg, fg, border) = switch (variant) {
      AppButtonVariant.primary => (AppColors.primary, AppColors.ink, null),
      AppButtonVariant.secondary => (
          AppColors.white,
          AppColors.ink,
          AppColors.line2,
        ),
      AppButtonVariant.ghost => (Colors.transparent, AppColors.ink, null),
      AppButtonVariant.dark => (AppColors.ink, AppColors.white, null),
      AppButtonVariant.danger => (
          AppColors.white,
          AppColors.danger,
          AppColors.line2,
        ),
    };

    final child = Row(
      mainAxisSize: block ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading) ...[
          SizedBox(
            width: 15,
            height: 15,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          ),
          Gaps.w8,
        ] else if (icon != null) ...[
          Icon(icon, size: _fontSize + 3, color: fg),
          Gaps.w8,
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.button.copyWith(fontSize: _fontSize, color: fg),
          ),
        ),
        if (trailingIcon != null) ...[
          Gaps.w6,
          Icon(trailingIcon, size: _fontSize + 3, color: fg),
        ],
      ],
    );

    return Opacity(
      opacity: disabled && !loading ? 0.45 : 1,
      child: SizedBox(
        width: block ? double.infinity : null,
        height: _height,
        child: Material(
          color: bg,
          clipBehavior: Clip.antiAlias,
          shape: border == null
              ? const RoundedRectangleBorder(borderRadius: Corners.rMd)
              : RoundedRectangleBorder(
                  borderRadius: Corners.rMd,
                  side: BorderSide(color: border),
                ),
          child: InkWell(
            onTap: disabled ? null : onPressed,
            splashColor: fg.withValues(alpha: 0.06),
            highlightColor: fg.withValues(alpha: 0.04),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: size == AppButtonSize.sm ? 12 : 18,
              ),
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// A square, quiet icon button for app bars and card corners.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.background = Colors.transparent,
    this.color = AppColors.ink,
    this.size = 40,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color background;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final button = SizedBox(
      width: size,
      height: size,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Icon(icon, size: size * 0.48, color: color),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}
