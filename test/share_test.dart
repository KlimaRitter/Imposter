import 'package:flutter_test/flutter_test.dart';

import 'package:imposter/l10n/strings.dart';
import 'package:imposter/main.dart';
import 'package:imposter/screens/categories_screen.dart';
import 'package:imposter/state/app_state.dart';
import 'package:imposter/state/share_code.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> freshState() async {
  SharedPreferences.setMockInitialValues({});
  return AppState.create(systemLocales: [const Locale('de')]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Teilen-Code', () {
    test('Hin und zurück, auch mit Umlauten, Arabisch und Emoji', () {
      final words = ['Spülmaschine', 'قهوة', 'Çay', 'Pizza 🍕'];
      final url = ShareCode.encode('Unsere WG', words);
      expect(url, startsWith('${ShareCode.webUrl}#k=1'));
      expect(Uri.parse(url).fragment, matches(RegExp(r'^k=1[\w-]+$')));
      final back = ShareCode.decode(url)!;
      expect(back.name, 'Unsere WG');
      expect(back.words, words);
    });

    test('Findet den Link mitten in einer Nachricht', () {
      final url = ShareCode.encode('Büro', ['Drucker', 'Kaffee']);
      final msg = 'Spiel Imposter mit „Büro“ (2 Wörter): $url\nBis gleich!';
      expect(ShareCode.decode(msg)?.words, ['Drucker', 'Kaffee']);
      // Auch der nackte Code ohne Adresse reicht.
      expect(ShareCode.decode(url.split('#k=').last)?.name, 'Büro');
    });

    test('Unsinn wird abgelehnt', () {
      for (final bad in [
        null,
        '',
        'hallo',
        'https://example.com',
        '${ShareCode.webUrl}#k=1',
        '${ShareCode.webUrl}#k=1%%%',
        '${ShareCode.webUrl}#k=9abc',
        ShareCode.encode('Nur eins', ['Wort']),
        ShareCode.encode('', ['a', 'b']),
      ]) {
        expect(ShareCode.decode(bad), isNull, reason: '$bad');
      }
    });

    test('Grenzen: Länge, Duplikate, Anzahl', () {
      final long = 'x' * 80;
      final url = ShareCode.encode(long, [
        long,
        'Tisch',
        'tisch',
        '  ',
        for (var i = 0; i < 400; i++) 'w$i',
      ]);
      final c = ShareCode.decode(url)!;
      expect(c.name.length, ShareCode.maxName);
      expect(c.words.first.length, ShareCode.maxWord);
      expect(c.words.where((w) => w.toLowerCase() == 'tisch').length, 1);
      expect(c.words.length, ShareCode.maxWords);
    });
  });

  group('Import', () {
    test('Neue Kategorie, Ergänzen, nichts Neues', () async {
      final s = await freshState();
      final shared = SharedCategory('WG', ['Sofa', 'Spüle', 'Putzplan']);
      expect(s.previewImport(shared), (3, false));
      expect(s.importCategory(shared), 3);
      final id = s.customCategories.single.id;
      expect(s.selectedCategoryIds, contains(id));

      // Gleicher Name (andere Schreibweise): nur fehlende Wörter dazu.
      final more = SharedCategory('wg', ['sofa', 'Balkon']);
      expect(s.previewImport(more), (1, true));
      expect(s.importCategory(more), 1);
      expect(s.customCategories.single.words, [
        'Sofa',
        'Spüle',
        'Putzplan',
        'Balkon',
      ]);
      expect(s.customCategories.single.name, 'WG');

      expect(s.importCategory(more), 0);
      expect(s.customCategories.length, 1);
    });
  });

  testWidgets('Teilen zeigt QR-Code, Link einfügen importiert', (tester) async {
    final l = L('de');
    final s = (await tester.runAsync(freshState))!;
    s.markIntroSeen();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ImposterApp(state: s));
    await tester.pumpAndSettle();

    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(MaterialPageRoute(builder: (_) => const CategoriesScreen()));
    await tester.pumpAndSettle();

    // Neue Kategorie anlegen und direkt aus dem Editor teilen.
    await tester.tap(find.text(l.t('newCategory')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Urlaub');
    // Unter zwei Wörtern gibt es noch nichts zu teilen.
    expect(find.text(l.t('shareCategory')), findsNothing);
    await tester.enterText(find.byType(TextField).last, 'Strand, Koffer, ');
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.t('shareCategory')));
    await tester.pumpAndSettle();
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text(l.t('shareLink')), findsOneWidget);
    Navigator.of(tester.element(find.byType(QrImageView))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.t('save')));
    await tester.pumpAndSettle();
    expect(s.customCategories.single.words, ['Strand', 'Koffer']);

    // Geteilten Link einfügen: Vorschau, dann übernehmen.
    await tester.tap(find.text(l.t('import')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'kaputt');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text(l.t('importInvalid')), findsOneWidget);

    final url = ShareCode.encode('Urlaub', ['Strand', 'Sonnencreme']);
    await tester.enterText(find.byType(TextField), 'Schau mal: $url');
    await tester.pumpAndSettle();
    expect(
      find.text(l.t('importMerge', {'name': 'Urlaub', 'n': 1})),
      findsOneWidget,
    );
    await tester.tap(find.text(l.t('importAdd')));
    await tester.pumpAndSettle();
    expect(s.customCategories.single.words, [
      'Strand',
      'Koffer',
      'Sonnencreme',
    ]);
    expect(
      find.text(l.t('importedMerge', {'n': 1, 'name': 'Urlaub'})),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
