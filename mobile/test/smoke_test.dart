import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wecollab_creator/app.dart';
import 'package:wecollab_creator/data/mock_repository.dart';
import 'package:wecollab_creator/state/app_state.dart';

Widget _app(AppState state) => ChangeNotifierProvider<AppState>.value(
      value: state,
      child: const WeCollabCreatorApp(),
    );

void main() {
  testWidgets('welcome screen is the way in', (tester) async {
    final state = AppState(MockCreatorRepository(latency: Duration.zero));
    await tester.pumpWidget(_app(state));
    await tester.pumpAndSettle();

    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('I already have an account'), findsOneWidget);
  });

  testWidgets('signing in lands on the feed', (tester) async {
    final state = AppState(MockCreatorRepository(latency: Duration.zero));
    await tester.pumpWidget(_app(state));
    await tester.pumpAndSettle();

    // testWidgets runs in fake async, so a real awaited Future.delayed would
    // never complete; runAsync lets the mock backend's timers fire.
    await tester.runAsync(() => state.signIn('aysel@mail.com', 'wecollab'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('WeCollab'), findsWidgets);
    expect(find.text('Near you'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
  });

  test('applying creates a booking for that campaign', () async {
    final state = AppState(MockCreatorRepository(latency: Duration.zero));
    await state.signIn('aysel@mail.com', 'wecollab');

    final target = state.campaigns.first;
    final before = state.bookings.length;
    await state.apply(
      campaignId: target.id,
      slots: [DateTime.now().add(const Duration(days: 2))],
      guests: 1,
    );

    expect(state.bookings.length, before + 1);
    expect(state.bookings.first.campaign.id, target.id);
  });

  test('saving a campaign is remembered', () async {
    final state = AppState(MockCreatorRepository(latency: Duration.zero));
    await state.signIn('aysel@mail.com', 'wecollab');

    final id = state.campaigns.first.id;
    expect(state.isSaved(id), isFalse);
    state.toggleSaved(id);
    expect(state.isSaved(id), isTrue);
    expect(state.savedCampaigns.single.id, id);
  });
}
