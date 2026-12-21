import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wecollab_creator/app.dart';
import 'package:wecollab_creator/data/mock_repository.dart';
import 'package:wecollab_creator/screens/auth/forgot_password_screen.dart';
import 'package:wecollab_creator/screens/profile/profile_pages.dart';
import 'package:wecollab_creator/screens/settings/settings_screen.dart';
import 'package:wecollab_creator/screens/venue/venue_profile_screen.dart';
import 'package:wecollab_creator/state/app_state.dart';

Widget _wrap(AppState state, Widget child) =>
    ChangeNotifierProvider<AppState>.value(
      value: state,
      child: MaterialApp(home: child),
    );

Future<AppState> _signedIn(WidgetTester tester) async {
  final state = AppState(MockCreatorRepository(latency: Duration.zero));
  await tester.runAsync(() => state.signIn('aysel@mail.com', 'wecollab'));
  return state;
}

void main() {
  testWidgets('forgot password asks for an email first', (tester) async {
    final state = AppState(MockCreatorRepository(latency: Duration.zero));
    await tester.pumpWidget(_wrap(state, const ForgotPasswordScreen()));
    expect(find.text('Reset password'), findsOneWidget);
    expect(find.text('Send code'), findsOneWidget);
  });

  testWidgets('settings lists every section', (tester) async {
    final state = await _signedIn(tester);
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_wrap(state, const SettingsScreen()));
    for (final t in [
      'Notifications',
      'Email and login',
      'Language',
      'Blocked venues',
      'Privacy',
      'Terms',
      'Creator guidelines',
      'Support',
      'Delete account',
    ]) {
      expect(find.text(t), findsWidgets, reason: t);
    }
  });

  testWidgets('profile pages render', (tester) async {
    final state = await _signedIn(tester);
    for (final page in [
      const InterestsScreen(),
      const SavedCampaignsScreen(),
      const ConnectedAccountsScreen(),
      const InviteScreen(),
      const PortfolioScreen(),
      const BlockedVenuesScreen(),
    ]) {
      await tester.pumpWidget(_wrap(state, page));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: '${page.runtimeType}');
    }
  });

  testWidgets('venue profile shows its campaigns', (tester) async {
    final state = await _signedIn(tester);
    final venue = state.campaigns.first.venue;
    await tester.pumpWidget(
      _wrap(state, VenueProfileScreen(venueId: venue.id)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining(venue.name.split(' ').first), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a new account goes through onboarding to the review screen',
      (tester) async {
    final state = AppState(MockCreatorRepository(latency: Duration.zero));
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const WeCollabCreatorApp(),
      ),
    );
    await tester.runAsync(
      () => state.signUp('New Person', 'n@mail.com', 'password1'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(state.inOnboarding, isTrue);
    expect(find.text('Enter the code'), findsOneWidget);
  });
}
