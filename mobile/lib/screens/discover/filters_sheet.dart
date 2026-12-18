import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/mock_data.dart';
import '../../models/enums.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/buttons.dart';
import '../../widgets/inputs.dart';

Future<void> showFiltersSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _FiltersSheet(),
  );
}

class _FiltersSheet extends StatefulWidget {
  const _FiltersSheet();

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  late Set<String> _categories;
  late Set<String> _types;
  String? _district;
  late bool _matchesOnly;

  @override
  void initState() {
    super.initState();
    final s = context.read<AppState>();
    _categories = {...s.categoryFilter};
    _types = {...s.typeFilter};
    _district = s.district;
    _matchesOnly = s.matchesOnly;
  }

  void _toggle(Set<String> set, String value) {
    setState(() {
      if (set.contains(value)) {
        set.remove(value);
      } else {
        set.add(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Insets.page,
          0,
          Insets.page,
          Insets.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(child: Text('Filters', style: AppText.h2)),
                TextButton(
                  onPressed: () => setState(() {
                    _categories = {};
                    _types = {};
                    _district = null;
                    _matchesOnly = false;
                  }),
                  child: Text(
                    'Reset',
                    style: AppText.label.copyWith(color: AppColors.accent),
                  ),
                ),
              ],
            ),
            Gaps.h16,
            const Text('Offer type', style: AppText.label),
            Gaps.h8,
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in CampaignType.values)
                  AppChip(
                    label: t.label,
                    selected: _types.contains(t.label),
                    onTap: () => _toggle(_types, t.label),
                  ),
              ],
            ),
            Gaps.h20,
            const Text('Category', style: AppText.label),
            Gaps.h8,
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in kCategories)
                  AppChip(
                    label: c,
                    selected: _categories.contains(c),
                    onTap: () => _toggle(_categories, c),
                  ),
              ],
            ),
            Gaps.h20,
            const Text('District', style: AppText.label),
            Gaps.h8,
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in kDistricts)
                  AppChip(
                    label: d,
                    selected: _district == d,
                    onTap: () =>
                        setState(() => _district = _district == d ? null : d),
                  ),
              ],
            ),
            Gaps.h8,
            AppSwitchRow(
              title: 'Only offers I qualify for',
              subtitle: 'Hide campaigns above your follower count.',
              value: _matchesOnly,
              onChanged: (v) => setState(() => _matchesOnly = v),
            ),
            Gaps.h16,
            AppButton(
              label: 'Show offers',
              block: true,
              size: AppButtonSize.lg,
              onPressed: () {
                context.read<AppState>().setFilters(
                      categories: _categories,
                      types: _types,
                      district: _district,
                      clearDistrict: _district == null,
                      matchesOnly: _matchesOnly,
                    );
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
