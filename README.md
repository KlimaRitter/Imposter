<p align="center">
  <img src="docs/icon.png" width="112" alt="App icon: retro sun with an eye mask">
</p>

<h1 align="center">Imposter</h1>

<p align="center">
  The party word game for one phone passed around the group.<br>
  Everyone knows the secret word – except one player.
</p>

<p align="center">
  <a href="../../releases/latest"><b>⬇ Download latest APK</b></a> (Android)<br>
  <a href="https://klimaritter.github.io/Imposter/"><b>▶ Start the web version</b></a> (any phone, including iPhone)
</p>

![Home screen, word card, reveal with score and round-by-round table](docs/screens.png)

## How to play

1. **Add players**, pick categories and choose how many imposters join the round.
2. **Pass the phone on.** Whoever is up next holds a finger on the card to see the word. The imposter only sees “You are the imposter” and, if enabled, the category as a hint.
3. **Say one word each**, something that fits the secret word without giving it away. The imposter has to bluff.
4. **Discuss and vote.** Everyone points at their suspect at the same time.
5. **Reveal and score.** Each imposter is scored separately: not caught +2, caught but guessed the word +1, caught and guessed wrong 0. Each non-imposter with a correct tip gets +1.

## What the app can do

| | |
|---|---|
| **Players** | Add, rename, remove (with undo). Set the order by dragging or shuffle. Everything stays saved. |
| **Words** | 8 categories with 100 words each in every language. Your own categories, each word as its own chip; comma-separated lists are split automatically. |
| **Sharing** | Pass your own categories on as a QR code or link. Receive them via scanner or pasted link; if the category already exists, only the new words are added. The link opens the web version, so it works on iPhone too. |
| **Round** | 1 to players − 2 imposters, hint on/off, discussion time 1, 3 or 5 minutes or no timer. Random starting player, screen stays awake. |
| **Scores** | Score table right after the reveal, ranking and a round-by-round table with the imposters marked. |
| **Languages** | German, English, Spanish, Italian, Turkish, Arabic (right to left). Defaults to the system language. |
| **Updates** | The app checks for a new version at startup and offers the download. Players and scores survive the update. |
| **Look** | “Groovy Seventies”: petrol, cream and rainbow colors, retro sun, gradient buttons. Shrikhand for headings, DM Sans for everything that needs fast reading. Themed icon from Android 13. |

## Installing

On the Android phone, open **[Releases → latest version](../../releases/latest)**, download `imposter-….apk` and open it. The first time, Android asks whether the browser may install apps: allow it.

Later updates announce themselves in the app. Tap **Download**, then open the APK and choose **Update**.

**No Android?** The browser works too: **[Open the web version](https://klimaritter.github.io/Imposter/)**. The web version (PWA) runs on any phone, including iPhone – just like the APK, only without the update check; the browser fetches the new version on reload itself. On the first visit a small popup offers to install it as an app; on iPhone, **Share → Add to Home Screen** puts it on the home screen with its own icon, opening full screen. Shared category links open this web version, so importing works on iPhone.

> **One-time reinstall:** `build-1` and all `design-…` preview versions were signed with changing test keys. Android accepts no update on top of those. Uninstall them once and install the new version; updates work directly after that.

## How releases are made

GitHub Actions builds the app on every push (`.github/workflows/apk.yml`): analysis, tests, then the APK.

- **Push to `main`** → release `build-<n>`, marked as “Latest”. Only these releases are reported to the app as updates.
- **Push to `design/…`** → preview version `design-<n>` to try out.
- Manually: **Actions → APK bauen → Run workflow**.

The **web version** is built by a second workflow (`.github/workflows/pwa.yml`): on every push to `main`, `flutter build web --release --base-href "/Imposter/"` runs and publishes `build/web` via GitHub Pages to **<https://klimaritter.github.io/Imposter/>**. The repo settings need **Settings → Pages** set to source “GitHub Actions” first. Manually: **Actions → PWA veröffentlichen → Run workflow**.

`<n>` is the workflow run number. It is built into the app as the build number (`--dart-define=BUILD_NUMBER`), and the app compares it against the newest release.

**Signing.** Updates only install if every APK is signed with the same key. The workflow reads it from two repo secrets:

| Secret | Content |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Keystore file, base64-encoded (alias `imposter`) |
| `ANDROID_KEYSTORE_PASSWORD` | Password for keystore and key |

Without the secrets, the build signs with a test key and warns in the log. Keep the keystore safe: if it is lost, everyone has to reinstall once.

**Update check.** The app queries `api.github.com/repos/KlimaRitter/Imposter/releases/latest` without logging in. This only works while the repo is **public**. If it is private, the app finds no updates, and the download link requires a GitHub login too.

## Developing

```bash
flutter pub get
flutter run                       # device or emulator
flutter test                      # logic, flow and update tests
flutter build web --release --base-href "/Imposter/"   # PWA as on GitHub Pages
dart run flutter_launcher_icons   # regenerate app icons from assets/icon/
```

Tested with Flutter 3.50 (Dart 3.14). From Flutter 3.47, the Material widgets come from the `material_ui` package. Local builds have no build number, count as a “test version” and do not look for updates on their own.

```
lib/
  main.dart                  app start, language, update check at startup
  theme.dart                 colors and fonts (Groovy Seventies)
  state/app_state.dart       game state, rules, scores, history, persistence
  state/updater.dart         update check via GitHub releases
  state/share_code.dart      category ↔ link (#k=…), limits against broken links
  data/words.dart            loads the word lists
  l10n/strings.dart          all texts in 6 languages
  screens/                   home, pass, discussion, reveal, scores, categories, share/import, settings
  widgets/groovy.dart        colors, rainbow arcs, retro sun, gradient buttons
  widgets/score_table.dart   score and round tables
  widgets/update_ui.dart     update hint and section in settings
assets/
  words/                     categories.json and one .tsv per category (one line = one term in all 6 languages)
  fonts/                     Shrikhand, DM Sans, Noto Sans Arabic (OFL)
  icon/                      app icon as SVG and PNG layers
web/                         PWA: index.html (iOS meta tags, install popup), manifest.json (icon, full screen, petrol #0C3D40), icons
docs/design/                 design proposals and the decision for “Groovy Seventies”
```

### Adding words

Each line of a `.tsv` file is one term in all six languages, separated by tabs, in the order `de en es it tr ar`. A test checks that every category has exactly 100 unique words in every language; if you change the count, adjust `test/app_test.dart`. For a new category, add a new `.tsv` and register it in `categories.json`.

## Licenses

Fonts: Shrikhand, DM Sans and Noto Sans Arabic under the SIL Open Font License (license texts in `assets/fonts/`).
