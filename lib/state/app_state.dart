import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/words.dart';
import '../l10n/strings.dart';
import 'share_code.dart';
import 'updater.dart';

/// Eine Wortkategorie – eingebaut oder selbst angelegt.
class Category {
  Category({
    required this.id,
    required this.name,
    required this.words,
    this.custom = false,
  });

  final String id;
  final String name;
  final List<String> words;
  final bool custom;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'words': words};

  static Category fromJson(Map<String, dynamic> j) => Category(
    id: j['id'] as String,
    name: j['name'] as String,
    words: (j['words'] as List).cast<String>(),
    custom: true,
  );
}

/// Eine laufende Runde: wer was sieht, wer anfängt.
class Round {
  Round({
    required this.players,
    required this.word,
    required this.category,
    required this.imposters,
    required this.starter,
    required this.showHint,
  });

  final List<String> players;
  final String word;
  final Category category;
  final Set<int> imposters;
  final int starter;
  final bool showHint;

  bool isImposter(int i) => imposters.contains(i);

  /// Sprechreihenfolge, beginnend bei der Startperson.
  List<String> get speakingOrder => [
    for (var k = 0; k < players.length; k++)
      players[(starter + k) % players.length],
  ];

  List<String> get imposterNames => [for (final i in imposters) players[i]];
}

enum Outcome { imposterWon, imposterGuessed, groupWon }

class RoundResult {
  RoundResult({required this.imposterOutcomes, required this.correctTips});

  final Map<String, Outcome> imposterOutcomes;
  final Set<String> correctTips;
}

/// Eine gewertete Runde für die Tabelle: wer mitspielte, wer Imposter war,
/// wer wie viele Punkte bekam.
class RoundRecord {
  RoundRecord({required this.imposters, required this.points});

  final Set<String> imposters;
  final Map<String, int> points;

  Map<String, dynamic> toJson() => {'i': imposters.toList(), 'p': points};

  static RoundRecord fromJson(Map<String, dynamic> j) => RoundRecord(
    imposters: (j['i'] as List).cast<String>().toSet(),
    points: (j['p'] as Map).cast<String, int>(),
  );
}

/// Akzentfarben für den eigenen Farbwunsch (Material-You-Seeds).
/// Der erste Wert ist der Schlüssel für den übersetzten Namen.
const accentSeeds = <(String, Color)>[
  ('accentBlue', Color(0xFF3D5BA9)),
  ('accentTeal', Color(0xFF006A60)),
  ('accentBerry', Color(0xFF8B4A62)),
  ('accentViolet', Color(0xFF6750A4)),
  ('accentCopper', Color(0xFF9A4521)),
];

class AppState extends ChangeNotifier {
  AppState(
    this._prefs,
    this.bank, {
    List<Locale>? systemLocales,
    Updater? updater,
  }) : updater = updater ?? Updater() {
    systemLanguage = _matchLanguage(
      systemLocales ?? WidgetsBinding.instance.platformDispatcher.locales,
    );
    _load();
    this.updater.addListener(notifyListeners);
  }

  /// Sucht nach neuen Versionen der App (GitHub-Releases).
  final Updater updater;

  void dismissUpdate() {
    updater.dismiss();
    _save();
  }

  static Future<AppState> create({List<Locale>? systemLocales}) async {
    final prefs = await SharedPreferences.getInstance();
    final bank = await WordBank.load();
    return AppState(prefs, bank, systemLocales: systemLocales);
  }

  final SharedPreferences _prefs;
  final WordBank bank;

  // ---- Sprache --------------------------------------------------------------
  /// Sprache des Geräts, auf eine unterstützte abgebildet (sonst Englisch).
  late String systemLanguage;

  /// Vom Nutzer gewählte Sprache; null = Systemsprache.
  String? languageOverride;

  String get lang => languageOverride ?? systemLanguage;

  static String _matchLanguage(List<Locale> locales) {
    for (final l in locales) {
      if (supportedLanguages.contains(l.languageCode)) return l.languageCode;
    }
    return 'en';
  }

  void setLanguage(String? code) {
    languageOverride = supportedLanguages.contains(code) ? code : null;
    _recentWords.clear();
    _save();
  }

  final _rng = Random();

  static const minPlayers = 3;
  static const timerOptions = [60, 180, 300, 0];

  // ---- Einstellungen & Daten ------------------------------------------------
  List<String> players = [];
  List<Category> customCategories = [];
  Set<String> selectedCategoryIds = {'essen', 'tiere', 'orte'};
  int imposterCount = 1;
  bool hintEnabled = true;
  int timerSeconds = 180;
  ThemeMode themeMode = ThemeMode.system;

  /// -1 = dynamische Farben (Hintergrundbild), sonst Index in [accentSeeds].
  int accentIndex = -1;
  Map<String, int> scores = {};
  int roundsPlayed = 0;

  /// Gewertete Runden, älteste zuerst (höchstens [maxHistory]).
  List<RoundRecord> history = [];
  static const maxHistory = 60;
  bool seenIntro = false;

  /// Ob das System dynamische Farben liefert (Android 12+). Nicht gespeichert.
  bool dynamicAvailable = false;

  final List<String> _recentWords = [];
  Round? round;

  /// Eingebaute Kategorien in der aktuellen Sprache.
  List<Category> get builtIns => [
    for (final id in bank.ids)
      Category(id: id, name: bank.name(id, lang), words: bank.words(id, lang)),
  ];

  List<Category> get allCategories => [...builtIns, ...customCategories];

  List<Category> get selectedCategories => allCategories
      .where((c) => selectedCategoryIds.contains(c.id) && c.words.isNotEmpty)
      .toList();

  /// Höchstens so viele Imposter, dass mindestens zwei das Wort kennen.
  int get maxImposters => max(1, players.length - 2);

  bool get canStart =>
      players.length >= minPlayers && selectedCategories.isNotEmpty;

  int get missingPlayers => max(0, minPlayers - players.length);

  /// Warum nicht gestartet werden kann – Textschlüssel für einen Hinweis.
  String? get startBlocker {
    if (missingPlayers == 1) return 'blockAddOne';
    if (missingPlayers > 1) return 'blockAddMany';
    if (selectedCategories.isEmpty) return 'blockCategory';
    return null;
  }

  // ---- Spieler --------------------------------------------------------------
  /// Gibt einen Fehler-Textschlüssel zurück oder null bei Erfolg.
  String? addPlayer(String raw) {
    final name = raw.trim();
    if (name.isEmpty) return 'errEmpty';
    if (name.length > 20) return 'errTooLong';
    if (players.any((p) => p.toLowerCase() == name.toLowerCase())) {
      return 'errDuplicate';
    }
    players.add(name);
    _save();
    return null;
  }

  void removePlayer(String name) {
    players.remove(name);
    imposterCount = imposterCount.clamp(1, maxImposters);
    _save();
  }

  String? renamePlayer(String old, String raw) {
    final name = raw.trim();
    if (name == old) return null;
    if (name.isEmpty) return 'errEmpty';
    if (name.length > 20) return 'errTooLong';
    if (players.any((p) => p.toLowerCase() == name.toLowerCase())) {
      return 'errDuplicate';
    }
    final i = players.indexOf(old);
    if (i < 0) return null;
    players[i] = name;
    if (scores.containsKey(old)) scores[name] = scores.remove(old)!;
    for (final h in history) {
      if (h.points.containsKey(old)) h.points[name] = h.points.remove(old)!;
      if (h.imposters.remove(old)) h.imposters.add(name);
    }
    _save();
    return null;
  }

  void reorderPlayer(int oldIndex, int newIndex) {
    final p = players.removeAt(oldIndex);
    players.insert(newIndex > oldIndex ? newIndex - 1 : newIndex, p);
    _save();
  }

  /// Setzt die Reihenfolge direkt (z. B. aus dem Sortier-Sheet).
  void setPlayerOrder(List<String> order) {
    if (order.length != players.length || !order.every(players.contains)) {
      return;
    }
    players = List.of(order);
    _save();
  }

  void shufflePlayers() {
    players.shuffle(_rng);
    _save();
  }

  // ---- Einstellungen --------------------------------------------------------
  void setImposterCount(int n) {
    imposterCount = n.clamp(1, maxImposters);
    _save();
  }

  void setHint(bool v) {
    hintEnabled = v;
    _save();
  }

  void setTimer(int s) {
    timerSeconds = s;
    _save();
  }

  void setThemeMode(ThemeMode m) {
    themeMode = m;
    _save();
  }

  void setAccent(int i) {
    accentIndex = i;
    _save();
  }

  void markIntroSeen() {
    seenIntro = true;
    _save();
  }

  // ---- Kategorien -----------------------------------------------------------
  void toggleCategory(String id) {
    selectedCategoryIds.contains(id)
        ? selectedCategoryIds.remove(id)
        : selectedCategoryIds.add(id);
    _save();
  }

  /// Zerlegt Eingabetext in Wörter: eine Zeile oder ein Komma pro Wort.
  static List<String> parseWords(String raw) {
    final seen = <String>{};
    return raw
        .split(RegExp(r'[\n,;]'))
        .map((w) => w.trim())
        .where((w) => w.isNotEmpty && seen.add(w.toLowerCase()))
        .toList();
  }

  void saveCustomCategory({
    String? id,
    required String name,
    required List<String> words,
  }) {
    if (id != null) {
      final i = customCategories.indexWhere((c) => c.id == id);
      if (i >= 0) {
        customCategories[i] = Category(
          id: id,
          name: name,
          words: words,
          custom: true,
        );
      }
    } else {
      final newId = 'custom_${DateTime.now().microsecondsSinceEpoch}';
      customCategories.add(
        Category(id: newId, name: name, words: words, custom: true),
      );
      selectedCategoryIds.add(newId);
    }
    _save();
  }

  /// Übernimmt eine geteilte Kategorie. Gibt es schon eine eigene mit
  /// gleichem Namen, kommen nur die fehlenden Wörter dazu.
  /// Gibt die Zahl der neuen Wörter zurück (0 = alles schon da).
  int importCategory(SharedCategory shared) {
    final key = shared.name.toLowerCase();
    final i = customCategories.indexWhere((c) => c.name.toLowerCase() == key);
    if (i < 0) {
      saveCustomCategory(name: shared.name, words: List.of(shared.words));
      return shared.words.length;
    }
    final old = customCategories[i];
    final known = {for (final w in old.words) w.toLowerCase()};
    final fresh = [
      for (final w in shared.words)
        if (known.add(w.toLowerCase())) w,
    ];
    if (fresh.isEmpty) return 0;
    saveCustomCategory(
      id: old.id,
      name: old.name,
      words: [...old.words, ...fresh],
    );
    selectedCategoryIds.add(old.id);
    _save();
    return fresh.length;
  }

  /// Wie viele Wörter ein Import neu brächte, und ob er eine
  /// vorhandene Kategorie ergänzt.
  (int fresh, bool merges) previewImport(SharedCategory shared) {
    final key = shared.name.toLowerCase();
    final old = customCategories
        .where((c) => c.name.toLowerCase() == key)
        .firstOrNull;
    if (old == null) return (shared.words.length, false);
    final known = {for (final w in old.words) w.toLowerCase()};
    return (shared.words.where((w) => known.add(w.toLowerCase())).length, true);
  }

  Category? deleteCustomCategory(String id) {
    final i = customCategories.indexWhere((c) => c.id == id);
    if (i < 0) return null;
    final removed = customCategories.removeAt(i);
    final wasSelected = selectedCategoryIds.remove(id);
    _lastDeleted = (i, removed, wasSelected);
    _save();
    return removed;
  }

  (int, Category, bool)? _lastDeleted;

  void undoDeleteCategory() {
    final d = _lastDeleted;
    if (d == null) return;
    customCategories.insert(d.$1.clamp(0, customCategories.length), d.$2);
    if (d.$3) selectedCategoryIds.add(d.$2.id);
    _lastDeleted = null;
    _save();
  }

  // ---- Spielablauf ----------------------------------------------------------
  Round startRound() {
    final cats = selectedCategories;
    final cat = cats[_rng.nextInt(cats.length)];

    // Wörter der letzten Runden möglichst nicht wiederholen.
    var pool = cat.words.where((w) => !_recentWords.contains(w)).toList();
    if (pool.isEmpty) pool = cat.words;
    final word = pool[_rng.nextInt(pool.length)];
    _recentWords.add(word);
    if (_recentWords.length > 30) _recentWords.removeAt(0);

    final idx = List.generate(players.length, (i) => i)..shuffle(_rng);
    final count = imposterCount.clamp(1, maxImposters);

    round = Round(
      players: List.of(players),
      word: word,
      category: cat,
      imposters: idx.take(count).toSet(),
      starter: _rng.nextInt(players.length),
      showHint: hintEnabled,
    );
    return round!;
  }

  void recordResult(RoundResult result) {
    final r = round;
    if (r == null) return;
    final pts = pointsFor(r, result);
    pts.forEach((name, p) => scores[name] = (scores[name] ?? 0) + p);
    history.add(RoundRecord(imposters: r.imposterNames.toSet(), points: pts));
    if (history.length > maxHistory) history.removeAt(0);
    roundsPlayed++;
    _save();
  }

  static Map<String, int> pointsFor(Round r, RoundResult result) {
    final points = {for (final name in r.players) name: 0};
    final imposters = r.imposterNames.toSet();
    for (final name in imposters) {
      final outcome = result.imposterOutcomes[name];
      if (outcome == Outcome.imposterWon) {
        points[name] = 2;
      } else if (outcome == Outcome.imposterGuessed) {
        points[name] = 1;
      }
    }
    for (final name in result.correctTips) {
      if (points.containsKey(name) && !imposters.contains(name)) {
        points[name] = points[name]! + 1;
      }
    }
    return points;
  }

  /// Rangliste der aktuellen Spieler (auch mit 0 Punkten).
  List<(String, int)> get leaderboard {
    final names = {
      ...players,
      ...scores.keys.where((k) => (scores[k] ?? 0) > 0),
    };
    final list = [for (final n in names) (n, scores[n] ?? 0)];
    list.sort(
      (a, b) => b.$2 != a.$2 ? b.$2.compareTo(a.$2) : a.$1.compareTo(b.$1),
    );
    return list;
  }

  void resetScores() {
    scores = {};
    roundsPlayed = 0;
    history = [];
    _save();
  }

  // ---- Persistenz -----------------------------------------------------------
  static const _key = 'imposter_state_v1';

  void _load() {
    try {
      final raw = _prefs.getString(_key);
      if (raw == null) return;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      players = (j['players'] as List? ?? []).cast<String>();
      customCategories = [
        for (final c in (j['custom'] as List? ?? []))
          Category.fromJson(c as Map<String, dynamic>),
      ];
      selectedCategoryIds =
          (j['selected'] as List? ?? ['essen', 'tiere', 'orte'])
              .cast<String>()
              .toSet();
      imposterCount = j['imposters'] as int? ?? 1;
      hintEnabled = j['hint'] as bool? ?? true;
      timerSeconds = j['timer'] as int? ?? 180;
      themeMode = ThemeMode.values[j['theme'] as int? ?? 0];
      accentIndex = j['accent'] as int? ?? -1;
      scores = (j['scores'] as Map? ?? {}).cast<String, int>();
      roundsPlayed = j['rounds'] as int? ?? 0;
      history = [
        for (final h in (j['history'] as List? ?? []))
          RoundRecord.fromJson(h as Map<String, dynamic>),
      ];
      seenIntro = j['intro'] as bool? ?? false;
      updater.dismissedBuild = j['updDismissed'] as int? ?? 0;
      languageOverride = j['lang'] as String?;
      if (!supportedLanguages.contains(languageOverride)) {
        languageOverride = null;
      }
    } catch (_) {
      // Beschädigte Daten: mit Standardwerten weitermachen.
    }
  }

  void _save() {
    notifyListeners();
    _prefs.setString(
      _key,
      jsonEncode({
        'players': players,
        'custom': [for (final c in customCategories) c.toJson()],
        'selected': selectedCategoryIds.toList(),
        'imposters': imposterCount,
        'hint': hintEnabled,
        'timer': timerSeconds,
        'theme': themeMode.index,
        'accent': accentIndex,
        'scores': scores,
        'rounds': roundsPlayed,
        'history': [for (final h in history) h.toJson()],
        'intro': seenIntro,
        'updDismissed': updater.dismissedBuild,
        'lang': languageOverride,
      }),
    );
  }
}

/// Macht den [AppState] im Widget-Baum verfügbar – ohne extra Paket.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
