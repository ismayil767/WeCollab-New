import 'package:flutter/material.dart';

import '../../models/campaign.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import 'campaign_card.dart';
import 'filters_sheet.dart';

/// "See all" from a feed rail: the same cards in a two-column grid.
class ResultsScreen extends StatelessWidget {
  const ResultsScreen({
    super.key,
    required this.title,
    required this.campaigns,
  });

  final String title;
  final List<Campaign> campaigns;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: title,
              action: CircleButton(
                icon: Icons.tune_rounded,
                border: AppColors.line2,
                onPressed: () => showFiltersSheet(context),
              ),
            ),
            Expanded(
              child: campaigns.isEmpty
                  ? const EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'Nothing here yet',
                      body:
                          'Try a wider search, or clear a filter or two and '
                          'look again.',
                    )
                  : LayoutBuilder(
                      builder: (context, box) {
                        const gutter = Layout.gutter;
                        final cardWidth =
                            (box.maxWidth - gutter * 2 - 12) / 2;
                        return SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(
                            gutter,
                            8,
                            gutter,
                            32,
                          ),
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 24,
                            children: [
                              for (final c in campaigns)
                                CampaignCard(campaign: c, width: cardWidth),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
