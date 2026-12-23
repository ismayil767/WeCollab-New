import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:wecollab_creator/app.dart';
import 'package:wecollab_creator/data/api_client.dart';
import 'package:wecollab_creator/data/api_repository.dart';
import 'package:wecollab_creator/data/creator_repository.dart';
import 'package:wecollab_creator/data/instagram_auth.dart';
import 'package:wecollab_creator/data/mock_repository.dart';
import 'package:wecollab_creator/state/app_state.dart';

const _creator = {'id': 'c1', 'name': 'Aysel', 'handle': 'aysel'};

/// An API that signs in, recording each request.
ApiCreatorRepository _repo({
  required AuthBrowser browser,
  required Map<String, Object?> signIn,
  List<http.Request>? log,
}) {
  final client = MockClient((req) async {
    log?.add(req);
    final body = req.url.path.endsWith('/url')
        ? {'url': 'https://wecollab.test/start'}
        : signIn;
    return http.Response(jsonEncode(body), 200);
  });
  return ApiCreatorRepository(
    ApiClient(baseUrl: 'https://api.test', client: client),
    openBrowser: browser,
  );
}

void main() {
  test('the challenge is the S256 example from RFC 7636', () {
    expect(
      challengeFor('dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk'),
      'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM',
    );
    expect(newVerifier(), hasLength(43));
    expect(newVerifier(), isNot(newVerifier()));
  });

  test('trades the ticket and the matching secret for a session', () async {
    final log = <http.Request>[];
    final repo = _repo(
      log: log,
      browser: (url) async {
        expect(url.toString(), 'https://wecollab.test/start');
        return Uri.parse('wecollab://auth?ticket=sealed%2Bticket');
      },
      signIn: {'token': 't', 'creator': _creator},
    );

    final result = await repo.signInWithInstagram();

    expect((result as InstagramSignedIn).creator.name, 'Aysel');
    final sent = jsonDecode(log.last.body) as Map<String, dynamic>;
    expect(sent['ticket'], 'sealed+ticket');
    expect(
      challengeFor(sent['verifier'] as String),
      log.first.url.queryParameters['challenge'],
    );
  });

  test('a new account comes back asking for an email', () async {
    final repo = _repo(
      browser: (_) async => Uri.parse('wecollab://auth?ticket=x'),
      signIn: {'pending': 'p', 'username': 'aysel.eats'},
    );
    final result = await repo.signInWithInstagram() as InstagramNeedsEmail;
    expect(result.pending, 'p');
    expect(result.username, 'aysel.eats');
  });

  test('closing the browser is not an error, a refusal is', () async {
    final closed = _repo(browser: (_) async => null, signIn: const {});
    expect(await closed.signInWithInstagram(), isNull);

    final refused = _repo(
      browser: (_) async =>
          Uri.parse('wecollab://auth?error=Sign-in%20was%20cancelled'),
      signIn: const {},
    );
    await expectLater(
      refused.signInWithInstagram(),
      throwsA(
        isA<ApiException>()
            .having((e) => e.message, 'message', 'Sign-in was cancelled'),
      ),
    );
  });

  testWidgets('Instagram sign-up asks for an email, then starts onboarding',
      (tester) async {
    final state = AppState(MockCreatorRepository(latency: Duration.zero));
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const WeCollabCreatorApp(),
      ),
    );
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Continue with Instagram'));
    await tester.pumpAndSettle();
    expect(find.text('One more thing'), findsOneWidget);
    expect(find.textContaining('@new.creator'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'new@mail.com');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(state.inOnboarding, isTrue);
    expect(state.creator?.instagram, 'new.creator');
    expect(find.text('Enter the code'), findsOneWidget);
  });
}
