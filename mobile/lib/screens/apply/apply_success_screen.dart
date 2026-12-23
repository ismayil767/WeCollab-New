import 'package:flutter/material.dart';

import '../../models/campaign.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/buttons.dart';

/// Apply / Success: a confirmation, what happens next, and a way back.
class ApplySuccessScreen extends StatelessWidget {
  const ApplySuccessScreen({super.key, required this.campaign});

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.page,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Layout.gutter),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  color: AppColors.greenSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 36,
                  color: AppColors.green,
                ),
              ),
              Gaps.h24,
              Text(
                'Application sent',
                style: AppText.title,
                textAlign: TextAlign.center,
              ),
              Gaps.h12,
              Text(
                '${campaign.venue.name} will pick one of your two times, or '
                'suggest another. You will hear back within a few days.',
                style: AppText.body,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              AppButton(
                label: 'Back to Explore',
                onPressed: () => Navigator.of(context)
                    .popUntil((route) => route.isFirst),
              ),
              Gaps.h12,
              AppButton(
                label: 'See my collabs',
                variant: AppButtonVariant.secondary,
                onPressed: () => Navigator.of(context)
                    .popUntil((route) => route.isFirst),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
