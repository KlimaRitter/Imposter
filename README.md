<p align="center">
  <img src="docs/icon.png" width="112" alt="App-Icon: Retro-Sonne mit Augenmaske">
</p>

<h1 align="center">Imposter</h1>

<p align="center">
  Das Party-Wortspiel für ein Handy, das reihum geht.<br>
  Alle kennen das geheime Wort – bis auf einen.
</p>

<p align="center">
  <a href="../../releases/latest"><b>⬇ Neueste APK herunterladen</b></a>
</p>

![Startseite, Wortkarte, Auflösung mit Punktestand und Runde-für-Runde-Tabelle](docs/screens.png)

## So wird gespielt

1. **Spieler eintragen**, Kategorien wählen und festlegen, wie viele Imposter mitspielen.
2. **Handy weitergeben.** Wer dran ist, hält den Finger auf die Karte und sieht das Wort. Der Imposter sieht nur „Du bist der Imposter“ und, wenn eingeschaltet, die Kategorie als Hinweis.
3. **Reihum ein Wort sagen**, das zum geheimen Wort passt, ohne es zu verraten. Der Imposter muss bluffen.
4. **Diskutieren und abstimmen.** Alle zeigen gleichzeitig auf ihren Verdacht.
5. **Auflösen und Punkte vergeben.** Imposter unentdeckt: +2 für den Imposter. Enttarnt, aber Wort erraten: +1 für den Imposter. Enttarnt und falsch geraten: +1 für alle anderen.

## Was die App kann

| | |
|---|---|
| **Spieler** | Hinzufügen, umbenennen, entfernen (mit Rückgängig). Reihenfolge per Ziehen festlegen oder mischen. Alles bleibt gespeichert. |
| **Wörter** | 8 Kategorien mit je 100 Wörtern in jeder Sprache. Eigene Kategorien, jedes Wort als eigener Chip; Listen mit Kommas werden automatisch aufgeteilt. |
| **Teilen** | Eigene Kategorien als QR-Code oder Link weitergeben. Empfangen per Scanner oder eingefügtem Link; gibt es die Kategorie schon, kommen nur die neuen Wörter dazu. Der Link öffnet die Web-Version, damit klappt es auch auf dem iPhone. |
| **Runde** | 1 bis Spieler − 2 Imposter, Hinweis an/aus, Diskussionszeit 1, 3 oder 5 Minuten oder ohne Timer. Zufällige Startperson, Bildschirm bleibt an. |
| **Punkte** | Punktestand-Tabelle direkt nach der Auflösung, Rangliste und Runde-für-Runde-Tabelle, in der die Imposter markiert sind. |
| **Sprachen** | Deutsch, Englisch, Spanisch, Italienisch, Türkisch, Arabisch (von rechts nach links). Standard ist die Systemsprache. |
| **Updates** | Die App schaut beim Start, ob es eine neue Version gibt, und bietet den Download an. Spieler und Punkte bleiben beim Update erhalten. |
| **Look** | „Groovy Seventies“: Petrol, Creme und Regenbogenfarben, Retro-Sonne, Verlaufs-Buttons. Shrikhand für Überschriften, DM Sans für alles, was man schnell lesen muss. Themed Icon ab Android 13. |

## Installieren

Auf dem Android-Handy **[Releases → neueste Version](../../releases/latest)** öffnen, `imposter-….apk` laden und öffnen. Beim ersten Mal fragt Android, ob der Browser Apps installieren darf: erlauben.

Spätere Updates meldet die App selbst. Ein Tipp auf **Herunterladen**, dann die APK öffnen und **Aktualisieren** wählen.

**Ohne Android** geht es auch im Browser: **[Web-Version öffnen](https://klimaritter.github.io/Imposter/)**. Die Web-Version (PWA) läuft auf jedem Handy, auch auf dem iPhone – genau wie die APK, nur ohne Update-Suche, der Browser holt sich die neue Version beim Neuladen selbst. Über **Teilen → Zum Home-Bildschirm hinzufügen** landet sie mit eigenem Icon als App auf dem Startbildschirm und öffnet dort im Vollbild. Geteilte Kategorien-Links öffnen diese Web-Version, damit der Import auf dem iPhone klappt.

> **Einmalig neu installieren:** `build-1` und alle `design-…`-Vorabversionen waren mit wechselnden Testschlüsseln signiert. Android nimmt darauf kein Update an. Deinstalliere sie einmal und installiere die neue Version, danach klappen Updates direkt.

## Wie Releases entstehen

GitHub Actions baut bei jedem Push die App (`.github/workflows/apk.yml`): Analyse, Tests, dann die APK.

- **Push auf `main`** → Release `build-<n>`, als „Latest“ markiert. Nur diese Releases meldet die App als Update.
- **Push auf `design/…`** → Vorabversion `design-<n>` zum Ausprobieren.
- Von Hand: **Actions → APK bauen → Run workflow**.

Die **Web-Version** baut ein zweiter Workflow (`.github/workflows/pwa.yml`): Bei jedem Push auf `main` läuft `flutter build web --release --base-href "/Imposter/"` und veröffentlicht `build/web` über GitHub Pages auf **<https://klimaritter.github.io/Imposter/>**. Vorher muss in den Repo-Einstellungen unter **Settings → Pages** als Quelle „GitHub Actions“ stehen. Von Hand: **Actions → PWA veröffentlichen → Run workflow**.

`<n>` ist die Nummer des Workflow-Laufs. Sie wird als Build-Nummer in die App eingebaut (`--dart-define=BUILD_NUMBER`), die App vergleicht sie mit dem neuesten Release.

**Signieren.** Updates lassen sich nur installieren, wenn jede APK mit demselben Schlüssel signiert ist. Der Workflow liest ihn aus zwei Repo-Secrets:

| Secret | Inhalt |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Keystore-Datei, base64-kodiert (Alias `imposter`) |
| `ANDROID_KEYSTORE_PASSWORD` | Passwort für Keystore und Schlüssel |

Fehlen die Secrets, signiert der Build mit einem Testschlüssel und warnt im Log. Den Keystore sicher aufbewahren: Geht er verloren, müssen alle einmal neu installieren.

**Update-Suche.** Die App fragt `api.github.com/repos/KlimaRitter/Imposter/releases/latest` ohne Anmeldung ab. Das funktioniert nur, solange das Repo **öffentlich** ist. Ist es privat, findet die App keine Updates, und auch der Download-Link braucht ein GitHub-Login.

## Entwickeln

```bash
flutter pub get
flutter run                       # Gerät oder Emulator
flutter test                      # Logik-, Ablauf- und Update-Tests
flutter build web --release --base-href "/Imposter/"   # PWA wie auf GitHub Pages
dart run flutter_launcher_icons   # App-Icons aus assets/icon/ neu erzeugen
```

Getestet mit Flutter 3.50 (Dart 3.14). Ab Flutter 3.47 kommen die Material-Widgets aus dem Paket `material_ui`. Lokale Builds haben keine Build-Nummer, gelten als „Testversion“ und suchen nicht von selbst nach Updates.

```
lib/
  main.dart                  App-Start, Sprache, Update-Suche beim Start
  theme.dart                 Farben und Schriften (Groovy Seventies)
  state/app_state.dart       Spielzustand, Regeln, Punkte, Verlauf, Speicherung
  state/updater.dart         Update-Suche über GitHub-Releases
  state/share_code.dart      Kategorie ↔ Link (#k=…), Grenzen gegen kaputte Links
  data/words.dart            Lädt die Wortlisten
  l10n/strings.dart          Alle Texte in 6 Sprachen
  screens/                   Start, Weitergeben, Diskussion, Auflösung, Punkte, Kategorien, Teilen/Import, Einstellungen
  widgets/groovy.dart        Farben, Regenbogen-Bögen, Retro-Sonne, Verlaufs-Buttons
  widgets/score_table.dart   Punktestand- und Runden-Tabelle
  widgets/update_ui.dart     Update-Hinweis und Abschnitt in den Einstellungen
assets/
  words/                     categories.json und je Kategorie eine .tsv (eine Zeile = ein Begriff in allen 6 Sprachen)
  fonts/                     Shrikhand, DM Sans, Noto Sans Arabic (OFL)
  icon/                      App-Icon als SVG und PNG-Ebenen
web/                         PWA: index.html (iOS-Meta-Tags), manifest.json (Icon, Vollbild, Petrol #0C3D40), Icons
docs/design/                 Designvorschläge und Entscheidung für „Groovy Seventies“
```

### Wörter ergänzen

Jede Zeile einer `.tsv`-Datei ist ein Begriff in allen sechs Sprachen, durch Tabs getrennt, Reihenfolge `de en es it tr ar`. Ein Test prüft, dass jede Kategorie in jeder Sprache genau 100 eindeutige Wörter hat; wer die Anzahl ändert, passt `test/app_test.dart` an. Für eine neue Kategorie eine neue `.tsv` anlegen und in `categories.json` eintragen.

## Lizenzen

Schriften: Shrikhand, DM Sans und Noto Sans Arabic unter der SIL Open Font License (Lizenztexte in `assets/fonts/`).
