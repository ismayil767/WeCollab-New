import 'package:flutter/material.dart';

import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../widgets/flow.dart';

class _Doc extends StatelessWidget {
  const _Doc({required this.title, required this.sections});

  final String title;
  final List<(String, String)> sections;

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      headerTitle: title,
      children: [
        Text(title, style: AppText.title),
        Gaps.h8,
        Text('Last updated December 2026', style: AppText.sub),
        Gaps.h24,
        for (final (h, body) in sections) ...[
          Text(h, style: AppText.h4),
          Gaps.h8,
          Text(body, style: AppText.body),
          Gaps.h24,
        ],
      ],
    );
  }
}

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) => const _Doc(
        title: 'Terms of service',
        sections: [
          (
            'What WeCollab is',
            'WeCollab connects local businesses with content creators in Baku. '
                'Venues offer a product, service or stay in exchange for '
                'content. WeCollab provides the tools, and is not a party to '
                'the agreement between a venue and a creator.',
          ),
          (
            'Eligibility and accounts',
            'You must be at least 18. Keep your login private and tell us if '
                'you think someone else used it. Creator accounts are free, and '
                'we review each profile before it can apply.',
          ),
          (
            'Collabs',
            'Applying is a promise to show up and post what the campaign asks '
                'for, on time. Cancelling less than 24 hours before a visit is '
                'a late cancellation and appears on your profile.',
          ),
          (
            'Your content',
            'You keep ownership of what you make. By taking part you let the '
                'venue reshare it as agreed in the campaign.',
          ),
          (
            'Contact',
            'Questions about these terms: hello@wecollab.az.',
          ),
        ],
      );
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) => const _Doc(
        title: 'Privacy policy',
        sections: [
          (
            'What we collect',
            'Your name, email, city and profile details, the social accounts '
                'you connect and their public numbers, and how you use the app.',
          ),
          (
            'How we use it',
            'To run WeCollab, match you with campaigns, send service '
                'notifications and keep the platform safe. We never read your '
                'messages on Instagram or TikTok.',
          ),
          (
            'Sharing',
            'Venues see your profile when you apply. Your contact details are '
                'shared only after a venue accepts you. We do not sell data.',
          ),
          (
            'Your rights',
            'You can edit your details, or delete your account from '
                'Settings at any time. Deleted profiles are anonymised.',
          ),
        ],
      );
}

class GuidelinesScreen extends StatelessWidget {
  const GuidelinesScreen({super.key});

  @override
  Widget build(BuildContext context) => const _Doc(
        title: 'Creator guidelines',
        sections: [
          (
            'Be real',
            'Post original content that you made, from your own account. No '
                'bought followers, no reposts of other people\'s work.',
          ),
          (
            'Be on time',
            'Arrive at the booked time, and post within the deadline on the '
                'campaign. If something comes up, tell the venue early.',
          ),
          (
            'Be honest',
            'Say what you thought, and tag the venue as the campaign asks. '
                'Keep deals on WeCollab, not in direct messages.',
          ),
          (
            'Be kind',
            'Venues are small teams. Rude or unsafe behaviour can end your '
                'account.',
          ),
        ],
      );
}
