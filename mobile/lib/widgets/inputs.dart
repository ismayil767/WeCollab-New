import 'package:flutter/material.dart';

import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

/// A labelled field: label, optional hint, the input, then an error line.
class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.child,
    this.label,
    this.hint,
    this.error,
    this.optional = false,
  });

  final Widget child;
  final String? label;
  final String? hint;
  final String? error;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Row(
            children: [
              Expanded(child: Text(label!, style: AppText.h5)),
              if (optional) Text('Optional', style: AppText.sub),
            ],
          ),
        if (hint != null) ...[Gaps.h4, Text(hint!, style: AppText.sub)],
        if (label != null || hint != null) Gaps.h10,
        child,
        if (error != null) ...[
          Gaps.h6,
          Text(
            error!,
            style: AppText.small.copyWith(color: AppColors.rose),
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
    this.prefixIcon,
    this.suffix,
    this.onChanged,
    this.textInputAction,
    this.onSubmitted,
    this.autofillHints,
    this.filled = false,
  });

  final TextEditingController? controller;
  final String? hintText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final int maxLines;
  final IconData? prefixIcon;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      maxLines: obscureText ? 1 : maxLines,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      style: AppText.body.copyWith(color: AppColors.ink),
      decoration: InputDecoration(
        hintText: hintText,
        fillColor: filled ? AppColors.surfaceAlt : AppColors.white,
        prefixIcon: prefixIcon == null
            ? null
            : Icon(prefixIcon, size: 18, color: AppColors.body),
        suffixIcon: suffix,
      ),
    );
  }
}

/// A row with a label, a supporting line and a switch.
class AppSwitchRow extends StatelessWidget {
  const AppSwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.lavender,
              borderRadius: Corners.tile,
            ),
            child: Icon(icon, size: 20, color: AppColors.accent),
          ),
          Gaps.w12,
        ],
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
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }
}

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
      children: [
        for (var i = 1; i <= 5; i++)
          GestureDetector(
            onTap: onChanged == null ? null : () => onChanged!(i),
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Icon(
                i <= value ? Icons.star_rounded : Icons.star_border_rounded,
                size: size,
                color: AppColors.amber,
              ),
            ),
          ),
      ],
    );
  }
}
