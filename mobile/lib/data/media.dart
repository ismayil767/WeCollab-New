import 'api_client.dart';

/// Turns an image path from the API into something [AppImage] can show.
///
/// The web app's photos (`/img/...`) ship inside this app as assets, so those
/// resolve locally and work offline. Anything else the API serves, such as a
/// venue's uploaded logo under `/uploads/...`, is fetched from the API host.
String? resolveMedia(String? path) {
  if (path == null || path.isEmpty) return null;
  if (path.startsWith('http')) return path;
  if (path.startsWith('assets/')) return path;
  if (path.startsWith('/img/')) return 'assets$path';
  if (path.startsWith('/')) return '${defaultApiBaseUrl()}$path';
  return path;
}

/// A campaign without a cover photo still gets a real picture: one of the hero
/// shots, chosen by id so a given campaign always shows the same one.
String fallbackCover(String id) {
  var h = 0;
  for (final unit in id.codeUnits) {
    h = (h * 31 + unit) & 0x7fffffff;
  }
  return 'assets/img/hero/${h % 7 + 1}.jpg';
}
