import 'package:flutter/material.dart';

import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

/// Labelled field wrapper, matching the web `Field` component.
class AppField extends StatelessWidget {
  const AppField({
    super.key,
    this.label,
    this.hint,
    this.optional = false,
    this.error,
    required this.child,
  });

  final String? label;
  final String? hint;
  final bool optional;
  final String? error;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Row(
            children: [
              Text(label!, style: AppText.label),
              if (optional) ...[
                Gaps.w8,
                Text('Optional', style: AppText.caption),
              ],
            ],
          ),
          if (hint != null) ...[Gaps.h4, Text(hint!, style: AppText.caption)],
          Gaps.h8,
        ],
        child,
        if (error != null) ...[
          Gaps.h6,
          Text(
            error!,
            style: AppText.caption.copyWith(color: AppColors.danger),
          ),
        ],
      ],
    );
  }
}

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.hintText,
    this.keyboardType,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
    this.prefixIcon,
    this.suffix,
    this.onChanged,
    this.textInputAction,
    this.onSubmitted,
    this.autofocus = false,
    this.enabled = true,
  });

  final TextEditingController? controller;
  final String? hintText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final int maxLines;
  final int? minLines;
  final IconData? prefixIcon;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      maxLines: obscureText ? 1 : maxLines,
      minLines: minLines,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: textInputAction,
      autofocus: autofocus,
      enabled: enabled,
      cursorColor: AppColors.accent,
      style: const TextStyle(
        fontFamily: kFontFamily,
        fontSize: 14.5,
        color: AppColors.ink,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: prefixIcon == null
            ? null
            : Icon(prefixIcon, size: 18, color: AppColors.faint),
        prefixIconConstraints:
            const BoxConstraints(minWidth: 42, minHeight: 42),
        suffixIcon: suffix,
      ),
    );
  }
}

/// Pill-shaped selectable chip used for filters and tags.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
    this.count,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.white : AppColors.ink3;
    return Material(
      color: selected ? AppColors.ink : AppColors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: Corners.rPill,
        side: BorderSide(color: selected ? AppColors.ink : AppColors.line2),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 14, color: fg), Gaps.w6],
              Text(
                label,
                style: AppText.label.copyWith(color: fg, fontSize: 13),
              ),
              if (count != null && count! > 0) ...[
                Gaps.w6,
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.white : AppColors.tint,
                    borderRadius: Corners.rPill,
                  ),
                  child: Text(
                    '$count',
                    style: AppText.micro.copyWith(
                      color: selected ? AppColors.ink : AppColors.ink3,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Toggle row used in settings and the apply sheet.
class AppSwitchRow extends StatelessWidget {
  const AppSwitchRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: Corners.rMd,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.label),
                  if (subtitle != null) ...[
                    Gaps.h4,
                    Text(subtitle!, style: AppText.caption),
                  ],
                ],
              ),
            ),
            Gaps.w12,
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

/// Star row for rating a venue.
class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.value,
    this.onChanged,
    this.size = 28,
  });

  final int value;
  final ValueChanged<int>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < value;
        return GestureDetector(
          onTap: onChanged == null ? null : () => onChanged!(i + 1),
          child: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Icon(
              filled ? Icons.star_rounded : Icons.star_outline_rounded,
              size: size,
              color: filled ? AppColors.primary : AppColors.line2,
            ),
          ),
        );
      }),
    );
  }
}
