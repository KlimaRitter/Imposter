# Imposter

Ein Party-Wortspiel für ein Handy, das herumgereicht wird. Gebaut mit Flutter und Material You.

Alle bekommen dasselbe geheime Wort, nur der Imposter nicht. Reihum sagt jede Person ein passendes Wort, dann wird diskutiert und abgestimmt.

## Funktionen

- **Spieler**: Spieler hinzufügen, umbenennen (antippen) und entfernen (mit Rückgängig). Die Namen bleiben gespeichert.
- **Kategorien**: 8 eingebaute Kategorien mit je 100 Wörtern, in jeder Sprache. Dazu eigene Kategorien (ein Wort pro Zeile oder mit Komma getrennt), bearbeiten und löschen mit Rückgängig.
- **Rolle aufdecken**: Die Karte gedrückt halten, dann ist die Rolle sichtbar. Beim Loslassen verschwindet sie sofort wieder.
- **Einstellungen pro Runde**: Imposter-Anzahl (höchstens Spieler − 2), Hinweis für den Imposter (zeigt die Kategorie), Diskussionszeit 1, 3 oder 5 Minuten oder aus.
- **Diskussion**: Timer mit Pause, zufällige Startperson und Sprechreihenfolge. Der Bildschirm bleibt währenddessen an.
- **Auflösung & Punkte**: Imposter unentdeckt → +2 · enttarnt, aber Wort erraten → +1 · enttarnt und falsch geraten → +1 für alle anderen. Dazu eine Rangliste mit Zurücksetzen.
- **Sprachen**: Deutsch, Englisch, Spanisch, Italienisch, Türkisch und Arabisch (von rechts nach links). Standardmäßig gilt die Systemsprache, in den Einstellungen lässt sie sich ändern. Die Sprache gilt für die Oberfläche und die eingebauten Wörter. Eigene Kategorien bleiben, wie sie eingegeben wurden.
- **Look „Groovy Seventies“**: dunkles Petrol, Regenbogen-Bögen, gestreifte Retro-Sonne, Verlaufs-Buttons von Gelb über Orange bis Pink. Überschriften in Shrikhand, Text in DM Sans, Arabisch in Noto Sans Arabic. Themed Icon ab Android 13.

## APK herunterladen

Bei jedem Push auf `main` baut GitHub Actions die App und hängt die APK an ein neues Release. Pushes auf `design/…`-Branches erscheinen als Vorabversion (Pre-release). Auf dem Handy öffnest du **Releases → neueste Version → `imposter-….apk`**. Du kannst den Bau auch von Hand starten: **Actions → APK bauen → Run workflow**.

Die APK ist mit einem Debug-Schlüssel signiert. Jeder Build hat einen anderen. Vor einem Update musst du die alte Version deshalb erst deinstallieren, dabei gehen Spieler und Punkte verloren.

## Starten

```bash
flutter pub get
flutter run              # angeschlossenes Gerät oder Emulator
flutter build apk        # Android-APK
flutter build ios        # iOS (auf einem Mac mit Xcode)
flutter test             # Logik- und Ablauf-Tests
```

Getestet mit Flutter 3.50 (Dart 3.14). Ab Flutter 3.47 kommen die Material-Widgets aus dem Paket `material_ui`.

## Aufbau

```
lib/
  main.dart                 App, Theme-Umschaltung, dynamische Farben
  theme.dart                Material-3-Theme
  state/app_state.dart      Spielzustand, Regeln, Punkte, Speicherung
  data/words.dart           Lädt die Wortlisten
  l10n/strings.dart         Alle Texte in 6 Sprachen
assets/words/
  categories.json           Kategorienamen je Sprache
  <kategorie>.tsv           100 Wörter, eine Zeile pro Begriff (de, en, es, it, tr, ar)
  screens/                  Start, Weitergeben, Diskussion, Auflösung, Punkte, Kategorien, Einstellungen
  widgets/section_card.dart
```

## Wörter ergänzen

Jede Zeile einer `.tsv`-Datei ist ein Begriff in allen sechs Sprachen, durch Tabs getrennt. So hat jede Sprache dieselben Begriffe. Ein Test prüft, dass jede Kategorie in jeder Sprache genau 100 eindeutige Wörter hat. Wenn du die Anzahl änderst, passe ihn in `test/app_test.dart` an.

Für eine neue Kategorie legst du eine neue `.tsv`-Datei an und trägst sie in `categories.json` ein.
