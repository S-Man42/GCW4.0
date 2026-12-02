# Stand der Technik (Flutter/Dart seit 2019)

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Entwurf (Runde 4.1) · Datum: 2026-12-01 · Betrifft: Z2

Nur was Entscheidungen beeinflusst. Was hier steht, ist Grundlage für ADR-0002 bis ADR-0011; es
ersetzt keine Messung. Mit **unverifiziert** markierte Punkte prüft das Prototyp (Runde 6).

## 1. Versionen

| Baustein | Stand | Quelle / Status |
|---|---|---|
| Flutter | 3.50.0 (bestätigt 2026-12-01) | `flutter --version` |
| Dart | 3.14.0 (bestätigt 2026-12-01) | `dart --version` |
| Material 3 | `package:material_ui` 1.11.x | UI-Spec nennt 1.11.1, `pubspec.lock` hat 1.11.0 |
| `go_router` | 17.0.0 (UI-Spec) | **unverifiziert** (Spike S10) |
| `intl` | 0.20.x, an `flutter_localizations` gebunden | UI-Spec ARC-12 |
| `flutter_lints` | 6.x | `pubspec.yaml` |
| Pub-Workspaces | Dart 3.6+, Glob 3.11+ | [dart.dev/tools/pub/workspaces](https://dart.dev/tools/pub/workspaces), 2026-12-01 |

## 2. Dart-Sprachmittel (entscheidungsrelevant)

| Mittel | Seit | Nutzen hier |
|---|---|---|
| Null Safety | 2.12 | Voraussetzung; keine Legacy-Optionen |
| Records | 3.0 | Wertobjekte ohne Zeremonie (z. B. `(id, text)`) |
| Patterns / `switch`-Ausdrücke | 3.0 | Fehler- und Typverteilung ohne `if`-Ketten |
| `sealed class` | 3.0 | `Result<T>`/`AppException` erschöpfend behandeln |
| Class modifiers (`final`, `interface`, `base`) | 3.0 | Verträge gegen ungewollte Vererbung absichern |
| Extension Types | 3.3 | IDs/Typen ohne Wrapper-Kosten (sparsam) |
| Makros | nicht produktiv | **nicht verwenden** |

Folge: `Result`/`AppException` als `sealed`, Feldtypen als Records/Enums, Dispatch per Pattern. Kein
`dynamic` in Kern-Schnittstellen (Analyzer: `strict-casts`, `strict-inference`, `strict-raw-types`).

## 3. Flutter (entscheidungsrelevant)

| Thema | Stand | Bedeutung |
|---|---|---|
| Material 3 | `material_ui` als Ersatz für `flutter/material.dart` | UI-Spec R1/ARC-3; `material_ui` wird wöchentlich veröffentlicht → exakt pinnen (ADR-0011) |
| Persistenz | `SharedPreferencesWithCache` | passt zu ADR-0004 (Records, ein Schlüssel je Record); SQLite bleibt vertraut (D8) |
| i18n | ARB + eigener Dart-Textkatalog | ADR-0019; Quelle im Tool-Ordner, Generator merged (Q-04) |
| Lazy Loading | `deferred as` | P4; auf Web wirksam, auf Android über Play Feature Delivery, auf iOS ohne Aufteilung (ARC-61) |
| Web | JS-Build (Code-Splitting); Wasm optional ohne Splitting | P4/BUILD-016, S-3 |
| Assets | Verzeichnis-Einträge **nicht rekursiv**; Paket-Assets über `packages/<pkg>/…` | Q-06/ADR-0003; Assets bleiben im Tool-Ordner |
| Assets, plattformspezifisch | ab Flutter 3.41 | Option für große Assets (Videos/Tokens), nicht notwendig |
| Asset-Transformation | Build-Time-Transformation per Paket | nicht vorgesehen; Assets bleiben Rohdateien |
| Pub-Workspaces | ein Lockfile, ein `dart pub get`, gemeinsamer Analyzer | ADR-0002; Voraussetzung Dart 3.6+ |
| Impeller | Standard-Renderer auf iOS/Android | keine Architekturentscheidung, nur Performance |

## 4. Was seit 2019 wegfällt oder ersetzt wird

| Alt | Neu | Grund |
|---|---|---|
| `provider` | `ChangeNotifier` + `ListenableBuilder`/`InheritedNotifier` | UI-Spec D2/ARC-10; weniger Abhängigkeit |
| `prefs` (Wrapper) | `SharedPreferencesWithCache` hinter `KeyValueStore` | ADR-0004; typisierte Records |
| `universal_html` | `package:web` + `dart:js_interop` | Web-Standard |
| `flutter/material.dart` | `material_ui` | Material 3, UI-Spec R1 |
| `dart:mirrors` | Generator | in Flutter-Apps nicht verfügbar; T2 |

## 5. Nicht verwenden

- **Reflection** (`dart:mirrors`): in Flutter nicht verfügbar; Registrierung nur per Codegen (T2).
- **Runtime-Codegen / versteckte Registries**: T2; Generatoren müssen sichtbar und getestet sein.
- **`build_runner` als Pflichtschritt**: zusätzliche Toolchain; der eigene Generator reicht und ist
  für Hobby-Maintainer leichter zu lesen (5.1 „einfachere Option").
- **`dynamic` in Kern-Schnittstellen**: erschwert Server-Schema und Tests.

## 6. Entscheidungsrelevanz

| Technik | ADR |
|---|---|
| Workspaces, Paketgrenze, Workspace-Risiken | 0002 |
| Records/Patterns/sealed, Generator, ARB | 0003, 0008 |
| `SharedPreferencesWithCache`, Records | 0004 |
| `go_router`, Pfad-URLs, `deferred`, Wasm, App Links | 0005 |
| `material_ui`, Paket-Pinning, Git-Forks | 0011 |
| Test-Harnisch, `flutter_test`, `integration_test` | 0009 |

## 7. Messungen

**Erledigt (2026-12-01, Spikes S-1/S-2/S-4/S-5/S-6):**

1. Flutter 3.50.0 / Dart 3.14.0 lokal bestätigt.
2. Workspace App + Kern + Server: `flutter pub get`, `dart compile exe`, Server läuft. Eigenständiges
   Dart-SDK fehlt (S-1b offen).
3. Kern-Assets in `flutter test`, `flutter build bundle` und `flutter build web` vorhanden.
4. Generator: 1.200 Ordner in 3,1 s, `--check` deterministisch.
5. Textkatalog: Platzhalter, Fallback, Plural bestanden.
6. Ausgabe: Schema, `Result`, `ToolOutput`, JSON-Roundtrip bestanden.

**Offen (S-3/S-7/S-8/S-9):**

1. `deferred` aus dem Kern unter JS und Wasm.
2. Web-Speicher (20 Tabs + 1.000 Verlaufseinträge).
3. Native Flavors (Icon, Name, ID, `appFlavor`) für Android/iOS.
4. Smoke-Laufzeit über die Registry.

## 8. Quellen

- Pub-Workspaces: <https://dart.dev/tools/pub/workspaces> (abgerufen 2026-12-01; Dart 3.14)
- Flutter-Assets: <https://docs.flutter.dev/ui/assets/assets-and-images> (abgerufen 2026-12-01;
  Verzeichnisse nicht rekursiv, Paket-Assets, plattformspezifische Assets ab 3.41)
- UI-Spezifikation `refactoring/ui/doc/spec/` (Versionen, `go_router`, ARB, Tabs, Lazy Loading)
- Eigene Messungen: [`bestand.md`](bestand.md)

## 9. Nachtrag Runde 4.1 (Review)

| Thema | Befund | Konsequenz |
|---|---|---|
| `gen-l10n` | erzeugt Flutter-Code, kein Lookup per Schlüssel | eigener Dart-Textkatalog (ADR-0019) |
| Ausgabe | `ToolOutput`/`run()` fehlten | Vertrag ergänzt (ADR-0020) |
| Generator | dynamischer Import neuer Ordner unmöglich | Bootstrap-Ausführung, ein Einstieg (ADR-0021) |
| Assets | kein Laden im Kern/Server | `AssetSource` + `GCW_ASSET_ROOT` (ADR-0021) |
| Reaktivität | `ChangeNotifier` ist Flutter | `GcwObservable` im Kern (ADR-0021) |
| CustomBody | Views nicht nachladbar | `custom_views.g.dart` deferred (ADR-0021) |
| Varianten | `dart-define` setzt keine Icons/IDs | native Flavors (ADR-0022) |
| Tests | 1.056 × 4 Pumps unrealistisch | ein generischer Smoke, Matrix in CI (TEST-017) |

## 10. Nachtrag Runde 4.4 (Voll-Review)

| Befund | Konsequenz |
|---|---|
| 233 Registry-Einträge async, Assets async | `runJob` als `Stream<JobEvent>` (ADR-0034) |
| 1.182 Einträge = 1.056 Tools | Zählung korrigiert (A-20) |
| 444/1.056 (42 %) galten als 501 | kuratierter Katalog, `omitted` = 404 (ADR-0030) |
| 214/506 Wurzeln mit Cross-Imports | Shared-Code-Extraktion vor Migration (ADR-0026) |
| 85/374 `config.file` | optional mit Defaults (ADR-0025) |
| Lock inkonsistent, Git ohne Commit | Caret + Lock + enforce, Ref-Pflicht (ADR-0027) |
| Unterseiten fehlen | `/tool/<id>/<subpath>` (NAV-002/019) |
| 23 Sprachen im Start | Katalog je Locale, `deferred` (L10N-018) |

Ungeprüft bleiben: Workspace ohne Flutter-SDK, `flutter:`-Assets im Dart-Paket, `deferred` unter Wasm,
Generator-Laufzeit. Sie sind Spikes S-1…S-10 (`refactoring/arc/spikes/README.md`), alle bestanden.
