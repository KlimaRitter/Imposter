import 'package:flutter_test/flutter_test.dart';
import 'package:imposter/main.dart';
import 'package:imposter/state/app_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> freshState([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  return AppState.create();
}

void main() {
  group('AppState', () {
    test('Spieler: Validierung, Duplikate, Umbenennen', () async {
      final s = await freshState();
      expect(s.addPlayer('  Lena '), isNull);
      expect(s.players, ['Lena']);
      expect(s.addPlayer('lena'), contains('schon dabei'));
      expect(s.addPlayer(''), isNotNull);
      expect(s.addPlayer('Max'), isNull);
      expect(s.renamePlayer('Max', 'Maxi'), isNull);
      expect(s.players, ['Lena', 'Maxi']);
      expect(s.canStart, isFalse);
      expect(s.startBlocker, 'Noch 1 Person hinzufügen');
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

    test('Punkte je Ausgang', () async {
      final s = await freshState();
      for (final n in ['A', 'B', 'C']) {
        s.addPlayer(n);
      }
      final r = s.startRound();
      final imp = r.imposterNames.single;
      final others = r.players.where((p) => p != imp);

      s.recordOutcome(Outcome.imposterWon);
      expect(s.scores[imp], 2);
      s.recordOutcome(Outcome.imposterGuessed);
      expect(s.scores[imp], 3);
      s.recordOutcome(Outcome.groupWon);
      expect(s.scores[imp], 3);
      for (final o in others) {
        expect(s.scores[o], 1);
      }
      expect(s.roundsPlayed, 3);
      expect(s.leaderboard.first, (imp, 3));
      s.resetScores();
      expect(s.roundsPlayed, 0);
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
      final again = await AppState.create();
      expect(again.players, ['Lena']);
      expect(again.timerSeconds, 60);
      expect(again.themeMode, ThemeMode.dark);
      expect(again.customCategories.single.words, ['Sofa', 'Spüle']);
    });
  });

  testWidgets('Kompletter Ablauf: Spieler → Rollen → Diskussion → Auflösung', (
    tester,
  ) async {
    final s = await freshState();
    s.markIntroSeen();
    s.setTimer(0);
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ImposterApp(state: s));
    await tester.pumpAndSettle();

    expect(find.text('Neue Runde'), findsOneWidget);
    expect(find.text('Noch 3 Personen hinzufügen'), findsOneWidget);

    // Spieler über das Sheet hinzufügen.
    await tester.tap(find.text('Spieler hinzufügen'));
    await tester.pumpAndSettle();
    for (final n in ['Lena', 'Max', 'Jonas']) {
      await tester.enterText(find.byType(TextField), n);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
    }
    expect(s.players, ['Lena', 'Max', 'Jonas']);
    Navigator.of(tester.element(find.byType(TextField))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Runde starten'));
    await tester.pumpAndSettle();
    final r = s.round!;

    for (var i = 0; i < 3; i++) {
      expect(find.text('Spieler ${i + 1} von 3'), findsOneWidget);
      expect(find.text(r.players[i]), findsWidgets);

      // Gedrückt halten zeigt die Rolle …
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Gedrückt halten zum Aufdecken')),
      );
      await tester.pumpAndSettle();
      if (r.isImposter(i)) {
        expect(find.text('Du bist der Imposter'), findsOneWidget);
        expect(find.text(r.word), findsNothing);
      } else {
        expect(find.text(r.word), findsOneWidget);
      }
      // … loslassen versteckt sie wieder.
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('Du bist der Imposter'), findsNothing);
      expect(find.text(r.word), findsNothing);

      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
    }

    expect(find.text('Diskussion'), findsOneWidget);
    expect(find.text('${r.players[r.starter]} beginnt'), findsOneWidget);
    await tester.tap(find.text('Imposter aufdecken'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Imposter zeigen'));
    await tester.pumpAndSettle();
    expect(find.text(r.imposterNames.single), findsWidgets);
    expect(find.text(r.word), findsOneWidget);

    await tester.ensureVisible(find.text('Erwischt und falsch geraten'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Erwischt und falsch geraten'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spieler & Kategorien ändern'));
    await tester.pumpAndSettle();

    expect(s.roundsPlayed, 1);
    expect(s.scores[r.imposterNames.single] ?? 0, 0);
    expect(find.text('Neue Runde'), findsOneWidget);
  });
}
