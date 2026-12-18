import 'package:flutter/material.dart';

import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/badges.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import 'login_screen.dart';
import 'signup_screen.dart';

/// First run: the pitch from the For Creators page, condensed to a phone.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  Insets.page,
                  Insets.xxl,
                  Insets.page,
                  Insets.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            color: AppColors.ink,
                            borderRadius: Corners.rSm,
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'W',
                            style: TextStyle(
                              fontFamily: kFontFamily,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 17,
                            ),
                          ),
                        ),
                        Gaps.w8,
                        const Text('WeCollab', style: AppText.h3),
                      ],
                    ),
                    Gaps.h32,
                    const AppBadge(
                      'For creators in Baku',
                      tone: BadgeTone.accent,
                    ),
                    Gaps.h16,
                    const Text(
                      'Get invited to\nBaku\u2019s best places.',
                      style: AppText.display,
                    ),
                    Gaps.h12,
                    const Text(
                      'Browse what venues are offering, apply in a tap, visit, '
                      'and post. No cold messages, no haggling.',
                      style: AppText.bodyLg,
                    ),
                    Gaps.h24,
                    const _PreviewCard(),
                    Gaps.h24,
                    const _Steps(),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(
                Insets.page,
                Insets.lg,
                Insets.page,
                Insets.lg,
              ),
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(top: BorderSide(color: AppColors.line)),
              ),
              child: Column(
                children: [
                  AppButton(
                    label: 'Create your creator account',
                    block: true,
                    size: AppButtonSize.lg,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SignupScreen(),
                      ),
                    ),
                  ),
                  Gaps.h8,
                  AppButton(
                    label: 'I already have an account',
                    block: true,
                    size: AppButtonSize.lg,
                    variant: AppButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const LoginScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      clip: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppImage(
            'assets/img/content/9.jpg',
            height: 150,
            width: double.infinity,
          ),
          Padding(
            padding: const EdgeInsets.all(Insets.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CupCup · Nasimi', style: AppText.caption),
                Gaps.h4,
                const Text('Coffee and cake for two', style: AppText.h3),
                Gaps.h8,
                const Text(
                  'In exchange for 1 Reel and 2 Stories',
                  style: AppText.bodySm,
                ),
                Gaps.h12,
                Row(
                  children: const [
                    AppBadge('You\u2019re a match', tone: BadgeTone.success),
                    Gaps.w6,
                    AppBadge('Barter', tone: BadgeTone.accent),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps();

  static const _steps = [
    ('Apply', 'Browse open offers and apply to the ones that fit you.'),
    ('Visit', 'Once a venue accepts, agree a time and visit.'),
    ('Post and deliver', 'Share your content and submit it in the app.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < _steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: Insets.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: AppColors.tint,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text('${i + 1}', style: AppText.label),
                ),
                Gaps.w12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_steps[i].$1, style: AppText.label),
                      Gaps.h4,
                      Text(_steps[i].$2, style: AppText.bodySm),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
