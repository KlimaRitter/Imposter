import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:imposter/state/updater.dart';

http.Client _client(int status, Map<String, dynamic> body) =>
    MockClient((_) async => http.Response(jsonEncode(body), status));

Map<String, dynamic> _release(String tag) => {
  'tag_name': tag,
  'html_url': 'https://example.org/r/$tag',
  'assets': [
    {
      'name': 'imposter-7.apk',
      'browser_download_url': 'https://example.org/a.apk',
    },
  ],
};

void main() {
  test('neuere Build-Nummer wird als Update erkannt', () async {
    final u = Updater(
      client: _client(200, _release('build-7')),
      currentBuild: 5,
    );
    await u.check();
    expect(u.status, UpdateStatus.available);
    expect(u.available!.build, 7);
    expect(u.available!.apkUrl, 'https://example.org/a.apk');
    expect(u.showBanner, isTrue);
    u.dismiss();
    expect(u.showBanner, isFalse);
  });

  test('gleiche oder ältere Version: aktuell', () async {
    final u = Updater(
      client: _client(200, _release('build-5')),
      currentBuild: 5,
    );
    await u.check();
    expect(u.status, UpdateStatus.upToDate);
    expect(u.available, isNull);
  });

  test('Designtest-Releases zählen nicht', () {
    expect(Updater.parseRelease(_release('design-9')), isNull);
  });

  test('Fehler: laut gemeldet, leise ignoriert', () async {
    final loud = Updater(client: _client(404, {}), currentBuild: 5);
    await loud.check();
    expect(loud.status, UpdateStatus.failed);
    final quiet = Updater(client: _client(404, {}), currentBuild: 5);
    await quiet.check(silent: true);
    expect(quiet.status, UpdateStatus.idle);
  });
}
