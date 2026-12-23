import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

/// The deep link the API sends the browser to when Instagram login is done.
/// It has to match the intent filter in `AndroidManifest.xml` and
/// `ExternalAuthService.MobileCallback` in the API.
const kAuthCallbackScheme = 'wecollab';

/// Opens [url] and completes with the deep link that ends the flow, or null
/// when the person closes the browser.
typedef AuthBrowser = Future<Uri?> Function(Uri url);

/// Uses a real browser tab, because Meta refuses logins inside a web view.
Future<Uri?> openAuthBrowser(Uri url) async {
  try {
    final result = await FlutterWebAuth2.authenticate(
      url: url.toString(),
      callbackUrlScheme: kAuthCallbackScheme,
    );
    return Uri.parse(result);
  } on PlatformException catch (e) {
    if (e.code == 'CANCELED') return null;
    throw Exception("Couldn't open Instagram login. Please try again.");
  }
}

/// A secret that stays in the app. Another app could register the same URL
/// scheme and catch the deep link, but the API only accepts it together with
/// this value (the same idea as PKCE).
String newVerifier() {
  final random = Random.secure();
  return _base64Url(List.generate(32, (_) => random.nextInt(256)));
}

String challengeFor(String verifier) =>
    _base64Url(sha256.convert(ascii.encode(verifier)).bytes);

String _base64Url(List<int> bytes) =>
    base64UrlEncode(bytes).replaceAll('=', '');
