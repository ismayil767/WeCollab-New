import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/auth/welcome_screen.dart';
import 'screens/onboarding/onboarding_flow.dart';
import 'screens/onboarding/review_screens.dart';
import 'screens/shell.dart';
import 'state/app_state.dart';
import 'theme/theme.dart';

class WeCollabCreatorApp extends StatelessWidget {
  const WeCollabCreatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WeCollab',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const _Gate(),
    );
  }
}

class _Gate extends StatelessWidget {
  const _Gate();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final Widget page;
    if (!state.signedIn) {
      page = const WelcomeScreen(key: ValueKey('welcome'));
    } else if (state.inOnboarding) {
      page = const OnboardingFlow(key: ValueKey('onboarding'));
    } else if (state.creator?.isRefused ?? false) {
      page = const RefusedScreen(key: ValueKey('refused'));
    } else if (state.approvedNotice) {
      page = const ApprovedScreen(key: ValueKey('approved'));
    } else {
      page = const AppShell(key: ValueKey('shell'));
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: page,
    );
  }
}
