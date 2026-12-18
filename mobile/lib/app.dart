import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/auth/welcome_screen.dart';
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
    final signedIn = context.select<AppState, bool>((s) => s.signedIn);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: signedIn
          ? const AppShell(key: ValueKey('shell'))
          : const WelcomeScreen(key: ValueKey('welcome')),
    );
  }
}
