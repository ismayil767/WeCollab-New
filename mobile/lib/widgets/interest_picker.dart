import 'package:flutter/material.dart';

import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

/// The topics a creator can post about, as listed in the onboarding frame.
const kInterestOptions = [
  'Food & Drink',
  'Coffee & Dessert',
  'Nightlife & Events',
  'Fashion & Style',
  'Beauty & Cosmetics',
  'Hair & Nails',
  'Fitness & Sport',
  'Health & Wellness',
  'Travel & Hotels',
  'Home & Interior',
  'Tech & Gadgets',
  'Cars & Motors',
  'Family & Kids',
  'Pets',
  'Art & Culture',
  'Photography',
  'Gaming',
  'Music',
  'Education & Career',
  'Local & City guide',
];

/// Wrap of selectable chips with a cap, e.g. "Pick up to 5".
class InterestPicker extends StatelessWidget {
  const InterestPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.max = 5,
  });

  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  final int max;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final option in kInterestOptions)
          _Chip(
            label: option,
            on: selected.contains(option),
            onTap: () {
              final next = {...selected};
              if (!next.remove(option)) {
                if (next.length >= max) return;
                next.add(option);
              }
              onChanged(next);
            },
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: on ? AppColors.accent : AppColors.white,
      shape: StadiumBorder(
        side: BorderSide(color: on ? AppColors.accent : AppColors.line2),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            label,
            style: AppText.label.copyWith(
              color: on ? AppColors.white : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared by the onboarding step and Profile > Interests.
Widget interestCounter(int count, int max) => Text(
      '$count of $max picked',
      textAlign: TextAlign.center,
      style: AppText.sub,
    );

const interestGap = Gaps.h12;
