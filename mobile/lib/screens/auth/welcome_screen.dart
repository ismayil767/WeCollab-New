import 'package:flutter/material.dart';

import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/buttons.dart';
import 'login_screen.dart';
import 'signup_screen.dart';

/// The first screen: the promise, then a way in.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Layout.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Gaps.h32,
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('WeCollab', style: AppText.h1),
                  Padding(
                    padding: const EdgeInsets.only(left: 3, bottom: 6),
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.amber,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                "Get invited to Baku's best places.",
                style: AppText.title.copyWith(fontSize: 34, height: 40 / 34),
              ),
              Gaps.h16,
              Text(
                'Apply to campaigns from restaurants, cafés and hotels. '
                'Visit, film, post — and keep what you earn.',
                style: AppText.body,
              ),
              Gaps.h32,
              const _Steps(),
              const Spacer(),
              AppButton(
                label: 'Create account',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SignupScreen(),
                  ),
                ),
              ),
              Gaps.h12,
              AppButton(
                label: 'I already have an account',
                variant: AppButtonVariant.secondary,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const LoginScreen(),
                  ),
                ),
              ),
              Gaps.h16,
            ],
          ),
        ),
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps();

  static const _items = [
    (Icons.send_rounded, 'Apply', 'Pick a campaign and two times.'),
    (Icons.storefront_rounded, 'Visit', 'Go, enjoy it, film as you go.'),
    (Icons.upload_rounded, 'Post and deliver', 'Share the link, get paid.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (icon, title, body) in _items)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.bodyStrong),
                      Gaps.h2,
                      Text(body, style: AppText.sub),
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
