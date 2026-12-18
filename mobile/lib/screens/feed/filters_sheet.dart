import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/mock_data.dart';
import '../../models/enums.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/buttons.dart';
import '../../widgets/pills.dart';

Future<void> showFiltersSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    builder: (_) => const FiltersSheet(),
  );
}

/// Grouped choice pills with a tick on the selected ones, and an amber
/// "Show N campaigns" bar at the bottom.
class FiltersSheet extends StatefulWidget {
  const FiltersSheet({super.key});

  @override
  State<FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<FiltersSheet> {
  late Set<String> _categories;
  late Set<String> _types;
  late String? _district;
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
      if (!set.remove(value)) set.add(value);
    });
  }

  int get _count {
    final all = context.read<AppState>().campaigns;
    return all.where((c) {
      if (_categories.isNotEmpty &&
          !c.categories.any(_categories.contains)) {
        return false;
      }
      if (_types.isNotEmpty && !_types.contains(c.type.name)) return false;
      if (_district != null && c.venue.district != _district) return false;
      if (_matchesOnly && c.matchScore < 80) return false;
      return true;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.88,
      maxChildSize: 0.94,
      builder: (_, controller) => Column(
        children: [
          Expanded(
            child: ListView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(
                Layout.gutter,
                8,
                Layout.gutter,
                16,
              ),
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Filters', style: AppText.title)),
                    LinkButton(
                      label: 'Clear all',
                      onPressed: () => setState(() {
                        _categories = {};
                        _types = {};
                        _district = null;
                        _matchesOnly = false;
                      }),
                    ),
                  ],
                ),
                Gaps.h24,
                _Group(
                  title: 'Category',
                  children: [
                    for (final c in kCategories)
                      ChoicePill(
                        label: c,
                        selected: _categories.contains(c),
                        onTap: () => _toggle(_categories, c),
                      ),
                  ],
                ),
                _Group(
                  title: 'Collab type',
                  children: [
                    for (final t in CampaignType.values)
                      ChoicePill(
                        label: t.label,
                        selected: _types.contains(t.name),
                        onTap: () => _toggle(_types, t.name),
                      ),
                  ],
                ),
                _Group(
                  title: 'District',
                  children: [
                    for (final d in kDistricts)
                      ChoicePill(
                        label: d,
                        selected: _district == d,
                        onTap: () => setState(
                          () => _district = _district == d ? null : d,
                        ),
                      ),
                  ],
                ),
                _Group(
                  title: 'Fit',
                  children: [
                    ChoicePill(
                      label: 'Strong matches only',
                      selected: _matchesOnly,
                      onTap: () =>
                          setState(() => _matchesOnly = !_matchesOnly),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(
              Layout.gutter,
              12,
              Layout.gutter,
              16,
            ),
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.line)),
            ),
            child: SafeArea(
              top: false,
              child: AppButton(
                label: 'Show $_count campaign${_count == 1 ? '' : 's'}',
                onPressed: () async {
                  final nav = Navigator.of(context);
                  await context.read<AppState>().setFilters(
                        categories: _categories,
                        types: _types,
                        district: _district,
                        clearDistrict: _district == null,
                        matchesOnly: _matchesOnly,
                      );
                  nav.pop();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.h3),
          Gaps.h12,
          Wrap(spacing: 10, runSpacing: 10, children: children),
        ],
      ),
    );
  }
}
