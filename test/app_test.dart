import 'package:flutter_test/flutter_test.dart';

import 'dart:io';

import 'package:imposter/data/words.dart';
import 'package:imposter/l10n/strings.dart';
import 'package:imposter/main.dart';
import 'package:imposter/screens/result_screen.dart';
import 'package:imposter/state/app_state.dart';
import 'package:imposter/widgets/groovy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> freshState({String system = 'de'}) async {
  SharedPreferences.setMockInitialValues({});
  return AppState.create(systemLocales: [Locale(system)]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Sprachen & Wörter', () {
    test('Jeder Text ist in allen 6 Sprachen vorhanden', () {
      for (final k in L.keys) {
        final row = L.row(k);
        expect(row.length, supportedLanguages.length, reason: k);
        expect(row.every((v) => v.trim().isNotEmpty), isTrue, reason: k);
        // Platzhalter müssen in jeder Übersetzung gleich sein.
        final ph = RegExp(r'\{\w+\}');
        final ref = ph.allMatches(row.first).map((m) => m[0]).toSet();
        for (final v in row) {
          expect(ph.allMatches(v).map((m) => m[0]).toSet(), ref, reason: k);
        }
      }
    });

    test('Jede Kategorie hat 100 eindeutige Wörter pro Sprache', () async {
      final bank = await WordBank.load();
      expect(bank.ids.length, 8);
      for (final id in bank.ids) {
        for (final lang in supportedLanguages) {
          final w = bank.words(id, lang);
          expect(w.length, 100, reason: '$id/$lang');
          expect(w.toSet().length, 100, reason: '$id/$lang');
          expect(bank.name(id, lang), isNotEmpty);
        }
      }
      expect(File('assets/words/categories.json').existsSync(), isTrue);
    });

    test('Systemsprache wird erkannt, Auswahl überschreibt sie', () async {
      final s = await freshState(system: 'tr');
      expect(s.lang, 'tr');
      final fr = await freshState(system: 'fr');
      expect(fr.lang, 'en'); // nicht unterstützt → Englisch
      s.setLanguage('es');
      expect(s.lang, 'es');
      expect(s.builtIns.first.name, 'Comida y bebida');
      s.setLanguage(null);
      expect(s.lang, 'tr');
    });
  });

  group('AppState', () {
    test('Spieler: Validierung, Duplikate, Umbenennen', () async {
      final s = await freshState();
      expect(s.addPlayer('  Lena '), isNull);
      expect(s.players, ['Lena']);
      expect(s.addPlayer('lena'), 'errDuplicate');
      expect(s.addPlayer(''), isNotNull);
      expect(s.addPlayer('Max'), isNull);
      expect(s.renamePlayer('Max', 'Maxi'), isNull);
      expect(s.players, ['Lena', 'Maxi']);
      expect(s.canStart, isFalse);
      expect(s.startBlocker, 'blockAddOne');
      s.addPlayer('Tom');
      expect(s.canStart, isTrue);
    });

    test('Imposter-Anzahl wird begrenzt', () async {
      final s = await freshState();
      for (final n in ['A', 'B', 'C', 'D']) {
        s.addPlayer(n);
      }
      s.setImposterCount(5);
      expect(s.imposterCount, 2); // 4 Spieler → max. 2 Imposter
      s.removePlayer('D');
      expect(s.imposterCount, 1);
    });

    test(
      'Runde: richtige Anzahl Imposter, Wort aus gewählter Kategorie',
      () async {
        final s = await freshState();
        for (final n in ['A', 'B', 'C', 'D', 'E']) {
          s.addPlayer(n);
        }
        s.selectedCategoryIds = {'tiere'};
        s.setImposterCount(2);
        for (var i = 0; i < 50; i++) {
          final r = s.startRound();
          expect(r.imposters.length, 2);
          expect(r.category.id, 'tiere');
          expect(r.category.words, contains(r.word));
          expect(r.speakingOrder.first, r.players[r.starter]);
          expect(r.speakingOrder.toSet(), r.players.toSet());
        }
      },
    );

    test('Wörter wiederholen sich nicht direkt', () async {
      final s = await freshState();
      for (final n in ['A', 'B', 'C']) {
        s.addPlayer(n);
      }
      s.saveCustomCategory(name: 'Mini', words: ['eins', 'zwei', 'drei']);
      s.selectedCategoryIds = {s.customCategories.first.id};
      final words = [for (var i = 0; i < 3; i++) s.startRound().word];
      expect(words.toSet().length, 3);
    });

    test('Punkte je Ausgang und richtiger Tipp', () async {
      final s = await freshState();
      for (final n in ['A', 'B', 'C']) {
        s.addPlayer(n);
      }
      final r = s.startRound();
      final imp = r.imposterNames.single;
      final others = r.players.where((p) => p != imp).toList();

      void record(Outcome outcome, Set<String> correctTips) {
        s.recordResult(
          RoundResult(
            imposterOutcomes: {imp: outcome},
            correctTips: correctTips,
          ),
        );
      }

      record(Outcome.imposterWon, {});
      expect(s.scores[imp], 2);
      record(Outcome.imposterGuessed, {others[0]});
      expect(s.scores[imp], 3);
      expect(s.scores[others[0]], 1);
      expect(s.scores[others[1]] ?? 0, 0);
      record(Outcome.groupWon, {others[1]});
      expect(s.scores[imp], 3);
      expect(s.scores[others[0]], 1);
      expect(s.scores[others[1]], 1);
      expect(s.roundsPlayed, 3);
      expect(s.leaderboard.first, (imp, 3));
      s.resetScores();
      expect(s.roundsPlayed, 0);
    });

    test('Mehrere Imposter werden einzeln gewertet', () async {
      final s = await freshState();
      for (final n in ['A', 'B', 'C', 'D', 'E']) {
        s.addPlayer(n);
      }
      s.setImposterCount(2);
      final r = s.startRound();
      final imposters = r.imposterNames;
      final others = r.players
          .where((p) => !r.imposterNames.contains(p))
          .toList();

      s.recordResult(
        RoundResult(
          imposterOutcomes: {
            imposters[0]: Outcome.imposterWon,
            imposters[1]: Outcome.groupWon,
          },
          correctTips: {others[0], imposters[0]},
        ),
      );

      expect(s.scores[imposters[0]], 2);
      expect(s.scores[imposters[1]] ?? 0, 0);
      expect(s.scores[others[0]], 1);
      expect(s.scores[others[1]] ?? 0, 0);
      expect(s.scores[others[2]] ?? 0, 0);
      expect(s.roundsPlayed, 1);
      expect(s.history.single.imposters, r.imposterNames.toSet());
    });

    test('Eigene Kategorien: Wörter parsen, löschen, rückgängig', () async {
      final s = await freshState();
      expect(AppState.parseWords('Pizza\n pasta, Pizza; ,Sushi'), [
        'Pizza',
        'pasta',
        'Sushi',
      ]);
      s.saveCustomCategory(name: 'WG', words: ['Sofa', 'Spüle']);
      final id = s.customCategories.single.id;
      expect(s.selectedCategoryIds, contains(id));
      s.deleteCustomCategory(id);
      expect(s.customCategories, isEmpty);
      s.undoDeleteCategory();
      expect(s.customCategories.single.name, 'WG');
      expect(s.selectedCategoryIds, contains(id));
    });

    test('Daten bleiben nach Neustart erhalten', () async {
      final s = await freshState();
      s.addPlayer('Lena');
      s.setTimer(60);
      s.setThemeMode(ThemeMode.dark);
      s.saveCustomCategory(name: 'WG', words: ['Sofa', 'Spüle']);
      s.setLanguage('it');
      final again = await AppState.create(systemLocales: [const Locale('de')]);
      expect(again.lang, 'it');
      expect(again.players, ['Lena']);
      expect(again.timerSeconds, 60);
      expect(again.themeMode, ThemeMode.dark);
      expect(again.customCategories.single.words, ['Sofa', 'Spüle']);
    });
  });

  testWidgets('Auflösung wertet jeden Imposter einzeln', (tester) async {
    final l = L('de');
    final s = (await tester.runAsync(() => freshState()))!;
    s.markIntroSeen();
    for (final n in ['A', 'B', 'C', 'D']) {
      s.addPlayer(n);
    }
    s.setImposterCount(2);
    final r = s.startRound();
    final imposters = r.imposterNames;
    final others = r.players
        .where((p) => !r.imposterNames.contains(p))
        .toList();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(ImposterApp(state: s));
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(MaterialPageRoute(builder: (_) => const ResultScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l.t('showImposters')));
    await tester.pumpAndSettle();
    for (final key in [
      'outcome-${imposters[0]}-imposterWon',
      'outcome-${imposters[1]}-groupWon',
      'tip-${others[0]}',
    ]) {
      await tester.ensureVisible(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
    }

    expect(s.roundsPlayed, 0);
    await tester.tap(find.text(l.t('changeSetup')));
    await tester.pumpAndSettle();

    expect(s.roundsPlayed, 1);
    expect(s.scores[imposters[0]], 2);
    expect(s.scores[imposters[1]] ?? 0, 0);
    expect(s.scores[others[0]], 1);
    expect(s.scores[others[1]] ?? 0, 0);
    expect(tester.takeException(), isNull);
  });

  for (final lang in ['de', 'ar']) {
    testWidgets('Kompletter Ablauf ($lang)', (tester) async {
      final l = L(lang);
      final s = (await tester.runAsync(() => freshState(system: lang)))!;
      s.markIntroSeen();
      s.setTimer(0);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ImposterApp(state: s));
      await tester.pumpAndSettle();

      if (lang == 'ar') {
        expect(
          Directionality.of(tester.element(find.text(l.t('newRound')))),
          TextDirection.rtl,
        );
      }
      expect(find.text(l.t('newRound')), findsOneWidget);
      expect(find.text(l.t('blockAddMany', {'n': 3})), findsOneWidget);

      // Spieler über das Sheet hinzufügen.
      await tester.tap(find.text(l.t('addPlayers')));
      await tester.pumpAndSettle();
      for (final n in ['Lena', 'Max', 'Jonas']) {
        await tester.enterText(find.byType(TextField), n);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();
      }
      expect(s.players, ['Lena', 'Max', 'Jonas']);
      Navigator.of(tester.element(find.byType(TextField))).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text(l.t('startRound')));
      await tester.pumpAndSettle();
      final r = s.round!;
      final other = r.players.firstWhere((p) => p != r.imposterNames.single);
      // Das Wort kommt aus der Liste der aktuellen Sprache.
      expect(s.bank.words(r.category.id, lang), contains(r.word));

      for (var i = 0; i < 3; i++) {
        expect(
          find.text(l.t('playerXofN', {'i': i + 1, 'n': 3})),
          findsOneWidget,
        );
        expect(find.text(r.players[i]), findsWidgets);

        // Gedrückt halten zeigt die Rolle …
        final gesture = await tester.startGesture(
          tester.getCenter(find.text(l.t('holdToReveal'))),
        );
        await tester.pumpAndSettle();
        if (r.isImposter(i)) {
          expect(find.text(l.t('youAreImposter')), findsOneWidget);
          expect(find.text(r.word), findsNothing);
        } else {
          expect(find.text(r.word), findsOneWidget);
        }
        // … loslassen versteckt sie wieder.
        await gesture.up();
        await tester.pumpAndSettle();
        expect(find.text(l.t('youAreImposter')), findsNothing);
        expect(find.text(r.word), findsNothing);

        await tester.tap(find.byType(GroovyButton));
        await tester.pumpAndSettle();
      }

      expect(find.text(l.t('discussion')), findsOneWidget);
      expect(
        find.text(l.t('starts', {'name': r.players[r.starter]})),
        findsOneWidget,
      );
      await tester.tap(find.text(l.t('revealImposter')));
      await tester.pumpAndSettle();

      await tester.tap(find.text(l.t('showImposter')));
      await tester.pumpAndSettle();
      expect(find.text(r.imposterNames.single), findsWidgets);
      expect(find.text(r.word), findsOneWidget);

      await tester.ensureVisible(find.text(l.t('caughtWrong')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.t('caughtWrong')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(ValueKey('tip-$other')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('tip-$other')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.t('changeSetup')));
      await tester.pumpAndSettle();

      expect(s.roundsPlayed, 1);
      expect(s.scores[r.imposterNames.single] ?? 0, 0);
      expect(s.scores[other], 1);
      expect(find.text(l.t('newRound')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
