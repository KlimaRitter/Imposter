import 'dart:convert';

/// Eigene Kategorien als Link oder QR-Code weitergeben.
///
/// Der Link zeigt auf die Web-Version, damit er auf jedem Handy etwas
/// Sinnvolles öffnet. Die Kategorie steckt im Fragment hinter `#k=` und
/// verlässt das Gerät damit nie Richtung Server:
///
///   `https://klimaritter.github.io/Imposter/#k=1…` (danach base64url)
///
/// Der Inhalt ist UTF-8-Text: erste Zeile der Name, danach ein Wort pro
/// Zeile. Die führende `1` ist die Formatversion.
abstract final class ShareCode {
  static const webUrl = 'https://klimaritter.github.io/Imposter/';
  static const _version = '1';

  /// Grenzen, damit niemand der App per Link Unsinn unterschiebt.
  static const maxName = 30;
  static const maxWord = 40;
  static const maxWords = 300;

  /// Ab dieser Länge passt der Link nicht mehr gut lesbar in einen QR-Code.
  static const qrLimit = 1800;

  static String encode(String name, List<String> words) {
    final text = [name.trim(), ...words.map((w) => w.trim())].join('\n');
    final b64 = base64Url.encode(utf8.encode(text)).replaceAll('=', '');
    return '$webUrl#k=$_version$b64';
  }

  /// Liest Name und Wörter aus einem Link, einem nackten Code oder einem
  /// ganzen Nachrichtentext, in dem der Link irgendwo steht.
  /// Gibt null zurück, wenn nichts Brauchbares drinsteht.
  static SharedCategory? decode(String? input) {
    if (input == null) return null;
    final m = RegExp(r'(?:^|[#?&\s])k=([A-Za-z0-9_\-]+)').firstMatch(input);
    final raw = m?[1] ?? input.trim();
    if (raw.length < 2 || !raw.startsWith(_version)) return null;
    var b64 = raw.substring(1);
    if (!RegExp(r'^[A-Za-z0-9_\-]+$').hasMatch(b64)) return null;
    b64 = b64.padRight((b64.length + 3) ~/ 4 * 4, '=');
    final String text;
    try {
      text = utf8.decode(base64Url.decode(b64));
    } on FormatException {
      return null;
    }
    final lines = text.split('\n').map((l) => l.trim()).toList();
    if (lines.isEmpty) return null;
    final name = _cut(lines.first, maxName);
    final seen = <String>{};
    final words = [
      for (final w in lines.skip(1))
        if (w.isNotEmpty && seen.add(_cut(w, maxWord).toLowerCase()))
          _cut(w, maxWord),
    ].take(maxWords).toList();
    if (name.isEmpty || words.length < 2) return null;
    return SharedCategory(name, words);
  }

  static String _cut(String s, int max) {
    final c = s.runes.toList();
    return c.length <= max ? s : String.fromCharCodes(c.take(max)).trim();
  }
}

class SharedCategory {
  const SharedCategory(this.name, this.words);
  final String name;
  final List<String> words;
}
