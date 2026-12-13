import 'dart:convert';

import 'package:flutter/services.dart';

import '../l10n/strings.dart';

/// Eingebaute Wortlisten in allen Sprachen.
///
/// Quelle sind die Tabellen unter `assets/words/<id>.tsv`: eine Zeile pro
/// Begriff, eine Spalte pro Sprache (de, en, es, it, tr, ar). Die Namen und
/// die Reihenfolge der Kategorien stehen in `assets/words/categories.json`.
class WordBank {
  WordBank(this._names, this._words);

  /// id → Name je Sprache
  final Map<String, Map<String, String>> _names;

  /// id → Sprache → Wörter
  final Map<String, Map<String, List<String>>> _words;

  List<String> get ids => _names.keys.toList();

  String name(String id, String lang) =>
      _names[id]?[lang] ?? _names[id]?['en'] ?? id;

  List<String> words(String id, String lang) => _words[id]?[lang] ?? const [];

  static Future<WordBank> load([AssetBundle? bundle]) async {
    final b = bundle ?? rootBundle;
    final meta = jsonDecode(
      await b.loadString('assets/words/categories.json'),
    ) as Map<String, dynamic>;
    final names = <String, Map<String, String>>{};
    final words = <String, Map<String, List<String>>>{};

    for (final e in meta.entries) {
      final row = (e.value as List).cast<String>();
      names[e.key] = {
        for (var i = 0; i < supportedLanguages.length; i++)
          supportedLanguages[i]: row[i],
      };
      words[e.key] = parseTsv(await b.loadString('assets/words/${e.key}.tsv'));
    }
    return WordBank(names, words);
  }

  /// Liest eine Tabelle mit Kopfzeile (Sprachcodes) in Sprache → Wörter.
  static Map<String, List<String>> parseTsv(String raw) {
    final lines = const LineSplitter()
        .convert(raw)
        .where((l) => l.trim().isNotEmpty)
        .toList();
    if (lines.isEmpty) return {};
    final header = lines.first.split('\t').map((h) => h.trim()).toList();
    final out = {for (final h in header) h: <String>[]};
    for (final line in lines.skip(1)) {
      final cells = line.split('\t');
      for (var i = 0; i < header.length && i < cells.length; i++) {
        final w = cells[i].trim();
        if (w.isNotEmpty) out[header[i]]!.add(w);
      }
    }
    return out;
  }
}
