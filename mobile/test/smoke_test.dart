import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wecollab_creator/app.dart';
import 'package:wecollab_creator/data/mock_repository.dart';
import 'package:wecollab_creator/state/app_state.dart';

void main() {
  Widget harness() => ChangeNotifierProvider(
        create: (_) =>
            AppState(MockCreatorRepository(latency: Duration.zero))
              ..bootstrap(),
        child: const WeCollabCreatorApp(),
      );

  testWidgets('starts on the welcome screen', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();
    expect(find.text('Create your creator account'), findsOneWidget);
  });

  testWidgets('signs in and lands on Discover', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    await tester.tap(find.text('I already have an account'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Campaigns for you'), findsOneWidget);
    expect(find.text('Coffee and cake for two'), findsWidgets);
  });

  test('mock repository hides campaigns already applied to', () async {
    final repo = MockCreatorRepository(latency: Duration.zero);
    await repo.signIn(email: 'a@b.az', password: 'Password123!');
    final open = await repo.campaigns();
    final bookings = await repo.bookings();
    final appliedTo = bookings.map((b) => b.campaign.id).toSet();
    expect(open.any((c) => appliedTo.contains(c.id)), isFalse);
  });

  test('applying moves a campaign out of discover', () async {
    final repo = MockCreatorRepository(latency: Duration.zero);
    await repo.signIn(email: 'a@b.az', password: 'Password123!');
    final before = await repo.campaigns();
    final target = before.first;
    await repo.apply(
      campaignId: target.id,
      slots: [DateTime.now().add(const Duration(days: 2))],
      guests: 1,
    );
    final after = await repo.campaigns();
    expect(after.any((c) => c.id == target.id), isFalse);
    expect(after.length, before.length - 1);
  });
}
