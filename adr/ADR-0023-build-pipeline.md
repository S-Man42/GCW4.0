# ADR-0023: Build-Pipeline (CI) als Pflichtbestandteil

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag   Klasse: C   Datum: 2026-12-01
Betrifft: T2, Q2, Q4, P1, P2, P4, P6

## Entscheidung

GC Wizard 4.0 bekommt eine **versionierte Build-Pipeline** auf Codeberg. Sie ist Pflicht, nicht
optional, weil die Qualitätszusagen sonst Papier sind:

- **Pull Request:** Generator-Drift, Format, Analyse, Kern-/Server-Tests, App-Smoke-Tests.
- **Main:** zusätzlich Web-Build (JS primär, Wasm optional), Server-Binary mit **eigenständigem Dart-SDK**
  (S-1b), Android-Debug-Build.
- **Tag/Release:** Android-AppBundles für `normal`/`gold`/`nightly`, iOS-Build (falls macOS-Runner),
  signierte Artefakte, Bundle-Report, OpenAPI, omitted-Liste; Store-Upload bleibt manuell.

Die Pipeline ist **Code** (`.woodpecker.yml` oder äquivalent) und wird reviewt wie Quellcode.

## Kontext

Der Bestand hat keine CI. T2 verlangt einen Generator, der automatisch läuft; ohne Pipeline bleibt
`tool/gen.dart --check` ein lokaler Test. Q2 verlangt prüfbare Tool-GUIs; ohne CI laufen die
Smoke-Tests nur auf dem Rechner des Autors. P1/P2/P4 erzeugen drei Varianten, ein Server-Binary und
einen Web-Build – alles Dinge, die nur reproduzierbar sind, wenn sie maschinell gebaut werden.
Der Review (M1/M12) und Q-10 haben die Lücke benannt.

## Optionen

| Option | Deckt IDs ab | Wartbarkeit | Abhängigkeiten | Migration | Web/Performance |
|---|---|---|---|---|---|
| 1. Keine CI, nur Pre-Commit | T2/Q2 nein | Qualität hängt an Disziplin | keine | – | – |
| 2. **Codeberg-Pipeline (PR/main/tag)** | T2, Q2, P1, P2, P4, P6 | reproduzierbar, sichtbar | Runner, Secrets | – | baut Web/Server/Varianten |
| 3. Externe CI (GitHub) | wie 2 | zweite Plattform | Konto, Spiegel | – | – |

## Begründung

Option 2 ist die einzige, die den Generator, die Tests und die drei Ausgabeformen (App, Web, Server)
auf demselben Stand prüft. Option 1 hatten wir, sie hat 52 leere `catch` und 0 aktive UI-Tests
zugelassen. Option 3 würde den Codeberg-Workflow der Maintainer verdoppeln.

## Stages (verbindlich)

| Stage | Inhalt | Abbruch |
|---|---|---|
| 0 Setup | Flutter 3.50.0/Dart 3.14.0, Pub-Cache | Version weicht ab |
| 1 Generate | `dart run tool/gen.dart` (Einträge, Summaries, Texte, Formate, Assets, Familien, Gruppen, Symbole, Suche, OpenAPI, omitted) | Drift |
| 2 Verify | `dart format --set-exit-if-changed`, `dart analyze` (Core/Server), `flutter analyze` (App) | Fehler/Warnung |
| 3 Test | `dart test` (Core/Server), `flutter test` (App, Standardmatrix) | rot |
| 4 Build | Web (JS primär, Wasm optional), Server (`dart compile exe`), Android Debug | Fehler |
| 5 Release (nur Tag) | AAB ×3, iOS (falls Runner), Bundle-Report, Artefakte | Fehler |
| 6 Publish | Artefakte an Release, Store-Upload manuell | – |

## Konsequenzen und Risiken

- **Kosten/Zeit:** PR-Ziel ≤ 15 min, Main ≤ 30 min, Release separat; Caching für Pub/Flutter.
- **Secrets:** Signierschlüssel nur auf geschützten Refs; PRs erhalten keine Secrets.
- **iOS:** macOS-Runner ist bei Codeberg nicht garantiert; iOS-Build ist optional und dokumentiert,
  Android/Web/Server sind Pflicht.
- **T2** wird erst „adressiert“, wenn die Pipeline auf dem Default-Branch grün läuft.
- **Prototyp:** baut dieselben Stages (ohne Signierung) und beweist die Pipeline.
- **Fehlalarme:** Flaky Widget-Tests werden repariert, nicht ignoriert; Deaktivieren nur mit Issue.

## Umkehrbarkeit / Überprüfen, wenn

Hoch: Die Pipeline ist Konfiguration; ein Wechsel des Backends ändert die Stages nicht. Überprüfen,
wenn die Laufzeit die Budgets reißt, iOS nicht verfügbar ist oder Codeberg die CI-Technik wechselt.

## Annahmen

Q-10 (CI ja), Q-03 (drei IDs), S-1b (eigenständiges Dart-SDK), S-8 (native Flavors). Der konkrete
Codeberg-Runner wird in Runde 6 bestätigt.

## Nachtrag Runde 4.4 (Voll-Review)

- Jeder Lauf: `dart pub get --enforce-lockfile`; zwei Images (reines Dart, Flutter).
- PR: `flutter test --exclude-tags golden,slow`; Main/Nacht: volle Matrix, Web, Server, Android.
- Tag/Release ist optional; iOS wird **manuell** gebaut (Codeberg nur Linux).

## Nachtrag Runde 4.6 (Runner)

Angenommen ist **Woodpecker CI** (A-21); im Prototyp wird der Runner bestätigt. Fallback:
Forgejo Actions. Die Stages (CI-001–024) bleiben unverändert.

