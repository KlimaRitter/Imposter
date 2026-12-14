import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

/// Build-Nummer dieser App. Der APK-Build im CI setzt sie per
/// `--dart-define=BUILD_NUMBER=<run_number>`; lokal ist sie 0.
const appBuild = int.fromEnvironment('BUILD_NUMBER');

/// Woher die Updates kommen: die Releases dieses GitHub-Repos.
const updateRepo = 'KlimaRitter/Imposter';

/// Ein gefundenes Update.
class UpdateInfo {
  const UpdateInfo({
    required this.build,
    required this.apkUrl,
    required this.pageUrl,
  });

  final int build;
  final String apkUrl;
  final String pageUrl;
}

enum UpdateStatus { idle, checking, upToDate, available, failed }

/// Fragt GitHub nach der neuesten Version und merkt sich das Ergebnis.
/// Nur Releases mit Tag `build-<n>` aus `main` zählen, Designtests nicht.
class Updater extends ChangeNotifier {
  Updater({http.Client? client, this.currentBuild = appBuild})
    : _client = client ?? http.Client();

  final http.Client _client;
  final int currentBuild;

  UpdateStatus status = UpdateStatus.idle;
  UpdateInfo? available;

  /// Version, für die der Hinweis auf der Startseite weggeklickt wurde.
  int dismissedBuild = 0;

  bool get showBanner => available != null && available!.build > dismissedBuild;

  /// Ohne Build-Nummer (lokaler Build) wird nicht automatisch gesucht.
  bool get isDevBuild => currentBuild == 0;

  Future<void> check({bool silent = false}) async {
    if (status == UpdateStatus.checking) return;
    status = UpdateStatus.checking;
    if (!silent) notifyListeners();
    try {
      final res = await _client
          .get(
            Uri.https('api.github.com', '/repos/$updateRepo/releases/latest'),
            headers: const {'Accept': 'application/vnd.github+json'},
          )
          .timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      final info = parseRelease(jsonDecode(res.body) as Map<String, dynamic>);
      if (info != null && info.build > currentBuild) {
        available = info;
        status = UpdateStatus.available;
      } else {
        available = null;
        status = UpdateStatus.upToDate;
      }
    } catch (_) {
      // Beim leisen Suchen beim Start keinen Fehler anzeigen.
      status = silent ? UpdateStatus.idle : UpdateStatus.failed;
    }
    notifyListeners();
  }

  void dismiss() {
    dismissedBuild = available?.build ?? dismissedBuild;
    notifyListeners();
  }

  /// Liest Tag `build-<n>` und die APK-Datei aus einer GitHub-Release-Antwort.
  static UpdateInfo? parseRelease(Map<String, dynamic> j) {
    final tag = j['tag_name'] as String? ?? '';
    final m = RegExp(r'^build-(\d+)$').firstMatch(tag);
    if (m == null) return null;
    final assets = (j['assets'] as List? ?? []).cast<Map<String, dynamic>>();
    final apks = assets
        .where((a) => (a['name'] as String? ?? '').endsWith('.apk'))
        .toList();
    final page = j['html_url'] as String? ?? '';
    // Bei mehreren APKs (arm64/armv7) wählt man auf der Release-Seite.
    return UpdateInfo(
      build: int.parse(m.group(1)!),
      apkUrl: apks.length == 1
          ? apks.first['browser_download_url'] as String? ?? page
          : page,
      pageUrl: page,
    );
  }
}
