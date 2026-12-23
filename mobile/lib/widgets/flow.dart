import 'package:flutter/material.dart';

import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';
import 'buttons.dart';
import 'common.dart';

/// The white form screen used by onboarding, password reset and most settings
/// pages: back button, a light title, content, and the primary action pinned to
/// the bottom with an optional quiet action beneath it.
class FlowScaffold extends StatelessWidget {
  const FlowScaffold({
    super.key,
    this.title,
    this.subtitle,
    this.headerTitle,
    required this.children,
    this.primaryLabel,
    this.onPrimary,
    this.loading = false,
    this.secondaryLabel,
    this.onSecondary,
    this.footer,
    this.canGoBack = true,
    this.step,
    this.steps,
    this.background = AppColors.white,
    this.headerAction,
  });

  final String? title;
  final String? subtitle;

  /// Small centred title in the header bar (settings pages use this instead of
  /// a big heading).
  final String? headerTitle;
  final List<Widget> children;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final bool loading;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final Widget? footer;
  final bool canGoBack;
  final int? step;
  final int? steps;
  final Color background;
  final Widget? headerAction;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            if (canGoBack)
              ScreenHeader(title: headerTitle, action: headerAction)
            else
              const SizedBox(height: 56),
            if (steps != null && step != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Layout.gutter,
                  4,
                  Layout.gutter,
                  0,
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < steps!; i++) ...[
                      if (i > 0) Gaps.w6,
                      Expanded(
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: i < step!
                                ? AppColors.accent
                                : AppColors.line,
                            borderRadius: Corners.pill,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  Layout.gutter,
                  24,
                  Layout.gutter,
                  24,
                ),
                children: [
                  if (title != null) Text(title!, style: AppText.title),
                  if (subtitle != null) ...[
                    Gaps.h12,
                    Text(subtitle!, style: AppText.body),
                  ],
                  if (title != null || subtitle != null) Gaps.h28,
                  ...children,
                ],
              ),
            ),
            if (primaryLabel != null || footer != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Layout.gutter,
                  8,
                  Layout.gutter,
                  16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (primaryLabel != null)
                      AppButton(
                        label: primaryLabel!,
                        loading: loading,
                        onPressed: onPrimary,
                      ),
                    if (secondaryLabel != null) ...[
                      Gaps.h8,
                      TextButton(
                        onPressed: onSecondary,
                        child: Text(
                          secondaryLabel!,
                          style: AppText.bodyStrong.copyWith(
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                    ],
                    if (footer != null) ...[Gaps.h8, footer!],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A rounded sheet with a grab handle, a heading and free content.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required Widget Function(BuildContext sheetContext) builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (c) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(c).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          Layout.gutter,
          10,
          Layout.gutter,
          20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.line2,
                  borderRadius: Corners.pill,
                ),
              ),
            ),
            builder(c),
          ],
        ),
      ),
    ),
  );
}

/// A radio-style choice row, as in the cancel and report reasons.
class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? AppColors.lavender : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: Corners.button,
          side: BorderSide(
            color: selected ? AppColors.accent : AppColors.line2,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: Corners.button,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(child: Text(label, style: AppText.body)),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  size: 20,
                  color: selected ? AppColors.accent : AppColors.faint,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A tappable row in a settings list: icon tile, title, optional value, chevron.
class MenuRow extends StatelessWidget {
  const MenuRow({
    super.key,
    required this.title,
    this.icon,
    this.subtitle,
    this.value,
    this.onTap,
    this.danger = false,
    this.trailing,
  });

  final String title;
  final IconData? icon;
  final String? subtitle;
  final String? value;
  final VoidCallback? onTap;
  final bool danger;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.rose : AppColors.ink;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            if (icon != null) ...[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: danger ? AppColors.roseSoft : AppColors.lavender,
                  borderRadius: Corners.tile,
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: danger ? AppColors.rose : AppColors.accent,
                ),
              ),
              Gaps.w12,
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppText.bodyStrong.copyWith(color: color),
                  ),
                  if (subtitle != null) ...[
                    Gaps.h2,
                    Text(subtitle!, style: AppText.sub),
                  ],
                ],
              ),
            ),
            if (value != null) ...[
              Text(value!, style: AppText.sub),
              Gaps.w6,
            ],
            trailing ??
                (onTap == null
                    ? const SizedBox.shrink()
                    : const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.faint,
                      )),
          ],
        ),
      ),
    );
  }
}

/// Shows an error from a failed request as a floating snackbar.
void showError(BuildContext context, Object error) {
  final text = error.toString().replaceFirst('Exception: ', '');
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

void showNote(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
