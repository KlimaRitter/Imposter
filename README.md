# Imposter

Ein Party-Wortspiel für ein Handy, das herumgereicht wird. Gebaut mit Flutter und Material You.

Alle bekommen dasselbe geheime Wort, nur der Imposter nicht. Reihum sagt jede Person ein passendes Wort, dann wird diskutiert und abgestimmt.

## Funktionen

- **Spieler**: Spieler hinzufügen, umbenennen (antippen) und entfernen (mit Rückgängig). Die Namen bleiben gespeichert.
- **Kategorien**: 8 eingebaute Kategorien mit je 40 Wörtern. Dazu eigene Kategorien (ein Wort pro Zeile oder mit Komma getrennt), bearbeiten und löschen mit Rückgängig.
- **Rolle aufdecken**: Die Karte gedrückt halten, dann ist die Rolle sichtbar. Beim Loslassen verschwindet sie sofort wieder.
- **Einstellungen pro Runde**: Imposter-Anzahl (höchstens Spieler − 2), Hinweis für den Imposter (zeigt die Kategorie), Diskussionszeit 1, 3 oder 5 Minuten oder aus.
- **Diskussion**: Timer mit Pause, zufällige Startperson und Sprechreihenfolge. Der Bildschirm bleibt währenddessen an.
- **Auflösung & Punkte**: Imposter unentdeckt → +2 · enttarnt, aber Wort erraten → +1 · enttarnt und falsch geraten → +1 für alle anderen. Dazu eine Rangliste mit Zurücksetzen.
- **Darstellung**: Auto, Hell oder Dunkel. Farben vom Hintergrundbild (Android 12+) oder eine von 5 Akzentfarben. Themed Icon ab Android 13.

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
  data/words.dart           Eingebaute Wortlisten
  screens/                  Start, Weitergeben, Diskussion, Auflösung, Punkte, Kategorien, Darstellung
  widgets/section_card.dart
```
