# 14 · Build-Pipeline

Status: Entwurf (Runde 4.3) · Datum: 2026-12-01 · Betrifft: T2, Q2, Q4, P1, P2, P4, P6

## 1. Pflicht und Trigger

| ID | Regel | Bezug | Prüfweg |
|---|---|---|---|
| CI-001 | Es MUSS eine versionierte Pipeline für Pull Requests, den Default-Branch und Tags geben. | T2, ADR-0023 | Review, Pipeline-Lauf |
| CI-002 | Pull Requests MÜSSEN mindestens die Stages Generate, Verify und Test ausführen. | Q2 | Pipeline-Lauf |
| CI-003 | Der Default-Branch MUSS zusätzlich Web, Server und Android bauen; ein Nachtlauf SOLL die volle Matrix fahren. | P2/P4 | Pipeline-Lauf |
| CI-004 | Ein Tag KANN die Release-Artefakte erzeugen; der Store-Upload bleibt manuell. | P1 | Release-Lauf |
| CI-005 | Ein roter Pflicht-Job MUSS den Merge blockieren. | Q2 | Repository-Regel |

## 2. Stages

| ID | Regel | Bezug | Prüfweg |
|---|---|---|---|
| CI-006 | Generierte Dateien DÜRFEN NICHT eingecheckt werden (ADR-0040); der Generator MUSS vor Analyse und Tests laufen (`dart run tool/gen.dart`). | T2, ADR-0021 | Pipeline-Lauf |
| CI-007 | Format und Analyse MÜSSEN laufen: `dart format --set-exit-if-changed`, `dart analyze` (Core/Server), `flutter analyze` (App). | Q3 | Pipeline-Lauf |
| CI-008 | Tests MÜSSEN laufen: `dart test` (Core/Server), `flutter test` (App, Standardmatrix). | Q2 | Pipeline-Lauf |
| CI-009 | Der Web-Build MUSS als JS erzeugt werden (Code-Splitting); ein Wasm-Build KANN zusätzlich entstehen, ohne Code-Splitting. | P4, BUILD-016, S-3 | Pipeline-Lauf |
| CI-010 | Der Server MUSS mit einem **eigenständigen Dart-SDK** als Binary gebaut werden (S-1b). | P2 | Pipeline-Lauf |
| CI-011 | Android MUSS auf dem Default-Branch und für Tags gebaut werden; die drei Flavors MÜSSEN auflösbar sein. | P1 | Pipeline-Lauf |
| CI-012 | iOS MUSS manuell gebaut werden, solange kein macOS-Runner verfügbar ist; der Verzicht wird dokumentiert. | P1 | Release/Review |
| CI-013 | Die volle Testmatrix (2 Größen × Textskala 1.0/3.0) läuft nur auf dem Default-Branch/Tag, nicht in jedem PR. | Q2 | Pipeline-Konfiguration |

## 3. Artefakte, Cache, Secrets

| ID | Regel | Bezug | Prüfweg |
|---|---|---|---|
| CI-014 | Artefakte MÜSSEN sein: Web-Bundle, Server-Binary, Android-AAB/APK, Bundle-Report, Server-Katalog, OpenAPI. | P1/P2/P4 | Release-Lauf |
| CI-015 | Pub- und Flutter-Caches MÜSSEN genutzt werden; die Laufzeitziele sind PR ≤ 15 min, Main ≤ 30 min. | Q4 | Pipeline-Lauf |
| CI-016 | Signierschlüssel und Tokens MÜSSEN ausschließlich auf geschützten Refs verfügbar sein; PRs erhalten keine Secrets. | Q1 | Repository-Regel |
| CI-017 | Aus einem Pull Request darf kein Deployment und kein Store-Upload erfolgen. | P1 | Pipeline-Konfiguration |
| CI-018 | Die Pipeline-Konfiguration MUSS im Repository liegen und reviewt werden. | Q4 | Review |

## 4. Prototyp

| ID | Regel | Bezug | Prüfweg |
|---|---|---|---|
| CI-019 | Das Prototyp MUSS dieselben Stages (Generate, Verify, Test, Web, Server, Android) in einer eigenen Pipeline bauen. | Runde 6 | Mini-CI-Lauf |
| CI-020 | Das Prototyp MUSS den Server mit eigenständigem Dart-SDK bauen und das Binary ausführen. | P2 | Mini-CI-Lauf |
| CI-021 | Das Prototyp MUSS den Web-Build als Artefakt behalten und den Bundle-Report zeigen. | P4 | Mini-CI-Lauf |
| CI-022 | Jeder Lauf MUSS mit `dart pub get --enforce-lockfile` auflösen. | Q4, ADR-0027 | Pipeline-Lauf |
| CI-023 | PRs MÜSSEN `flutter test --exclude-tags golden,slow` fahren; die volle Matrix läuft auf Main/Nacht. | Q2 | Pipeline-Lauf |
| CI-024 | Die Pipeline MUSS zwei Images nutzen: reines Dart (Core/Server) und Flutter (App/Web). | P2 | Pipeline-Lauf |

## 5. Fehlerfälle

| Fall | Erwartung |
|---|---|
| Generatorlauf fehlt/fehlschlägt | Lauf rot, Meldung mit Ursache; kein Auto-Commit |
| Flaky Widget-Test | Issue, Reparatur; kein stilles Überspringen |
| iOS-Runner fehlt | dokumentierter Verzicht, Android/Web/Server bleiben Pflicht |
| Secret fehlt | Release rot, PR bleibt grün |
| Cache defekt | Lauf ohne Cache, kein Abbruch |
