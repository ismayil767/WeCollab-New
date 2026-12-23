import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import '../../widgets/flow.dart';
import '../settings/support_screen.dart';

const _checks = [
  'Public Creator or Business account',
  'Posted in the last 30 days',
  'Original content, made by you',
  'Engagement rate',
  'A real bio and profile photo',
  'Based in or around Baku',
];

/// "In review": what we check, how long it takes, and a way to look around
/// meanwhile.
class ReviewQueueScreen extends StatelessWidget {
  const ReviewQueueScreen({super.key, this.fromOnboarding = false});

  final bool fromOnboarding;

  void _lookAround(BuildContext context) {
    final state = context.read<AppState>();
    Navigator.of(context).popUntil((r) => r.isFirst);
    if (fromOnboarding) state.finishOnboarding();
  }

  Future<void> _notify(BuildContext context) async {
    final on = await showAppSheet<bool>(
      context,
      builder: (c) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Never miss anything', style: AppText.h2),
          Gaps.h12,
          Text(
            'Get a notification when you\'re approved, when a venue accepts '
            'you and before each visit.',
            style: AppText.body,
          ),
          Gaps.h24,
          AppButton(
            label: 'Turn on notifications',
            onPressed: () => Navigator.of(c).pop(true),
          ),
          Gaps.h8,
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(c).pop(false),
              child: Text('Not now', style: AppText.bodyStrong),
            ),
          ),
        ],
      ),
    );
    if (on == true && context.mounted) {
      showNote(context, "We'll let you know here as soon as there's news.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      canGoBack: !fromOnboarding,
      title: 'In review',
      subtitle:
          'Hang tight while we review your application. It usually takes '
          'less than 24 hours.',
      primaryLabel: 'Notify me',
      onPrimary: () => _notify(context),
      secondaryLabel: 'Look around while you wait',
      onSecondary: () => _lookAround(context),
      children: [
        Text('WHAT WE CHECK', style: AppText.eyebrow),
        Gaps.h16,
        for (final c in _checks)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  size: 20,
                  color: AppColors.accent,
                ),
                Gaps.w12,
                Expanded(child: Text(c, style: AppText.body)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Shown at sign-in when a profile was refused: the reason, and a way to fix it
/// and send it again.
class RefusedScreen extends StatefulWidget {
  const RefusedScreen({super.key});

  @override
  State<RefusedScreen> createState() => _RefusedScreenState();
}

class _RefusedScreenState extends State<RefusedScreen> {
  bool _busy = false;

  Future<void> _again() async {
    final state = context.read<AppState>();
    setState(() => _busy = true);
    try {
      state.applyCreator(await state.repo.submitForReview());
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final creator = context.watch<AppState>().creator!;
    return FlowScaffold(
      canGoBack: false,
      title: 'One thing to fix',
      subtitle: "We couldn't approve your profile yet. It's an easy fix.",
      primaryLabel: 'Send for review again',
      loading: _busy,
      onPrimary: _again,
      secondaryLabel: 'Contact support',
      onSecondary: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const SupportScreen()),
      ),
      footer: TextButton(
        onPressed: () => context.read<AppState>().signOut(),
        child: Text('Sign out', style: AppText.sub),
      ),
      children: [
        SectionCard(
          color: AppColors.lavender,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('REASON', style: AppText.eyebrow),
              Gaps.h8,
              Text(
                creator.reviewNote ?? 'Your profile needs a little more detail.',
                style: AppText.body.copyWith(color: AppColors.ink),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "You're in": shown once, when a profile that was waiting gets approved.
class ApprovedScreen extends StatelessWidget {
  const ApprovedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AppState>().creator?.firstName ?? '';
    const steps = [
      ('Apply to a campaign', 'Pick a venue and send your request'),
      ('Book your visit', 'Choose a date, the venue confirms it'),
      ('Visit, post, get rated', 'Share the content to complete the collab'),
    ];
    return FlowScaffold(
      canGoBack: false,
      title: "You're in, $name",
      subtitle: "Your profile is approved. Here's how it works.",
      primaryLabel: 'Start exploring',
      onPrimary: () => context.read<AppState>().dismissApproved(),
      children: [
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.lavender,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: AppText.label.copyWith(color: AppColors.accent),
                  ),
                ),
                Gaps.w12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(steps[i].$1, style: AppText.h5),
                      Gaps.h2,
                      Text(steps[i].$2, style: AppText.sub),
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
