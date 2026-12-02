# Spike S-3 – `deferred` unter JS und Wasm

Hinweis: KI-unterstützter Entwurf, nicht reviewt

**Frage:** Liefert `deferred as` im Flutter-Web-Build echte Teildateien, und gilt das auch für
`--wasm`? (P4, UIX-APP-012, ADR-0005/0021)

**Code:** Flutter-App mit 10 Modulen (`lib/mods/mNN.dart`), die nur über `loadLibrary()` in einer
`Future`-Funktion erreichbar sind; je Modul eine Button-Aktion. Zwei Läufe: `flutter build web --release`
und `flutter build web --release --wasm`, danach Namen und Größen der Artefakte geprüft und die
Modulinhalte (`module-01` … `module-10`) in den Dateien gesucht.

**Ergebnis (2026-12-01, Flutter 3.50.0 / Dart 3.14.0):**

| Build | `main` | Teildateien | Module im Hauptbundle? |
|---|---|---|---|
| JS (`dart2js`) | 1,88 MB | `main.dart.js_1…10.part.js` (je 292 B, mit Modulcode) | nein |
| Wasm (`dart2wasm`) | `main.dart.wasm` 1,48 MB | keine | ja, alle 10 |

**Ergebnis in 3 Zeilen:** JS splittet wie gewünscht und hält den Tool-Code aus dem Startbundle
(`module-01` fehlt in `main.dart.js`). Wasm bündelt alle `deferred`-Importe in `main.dart.wasm`; der
Wasm-Build enthält zusätzlich den JS-Fallback **mit** Teildateien. Damit gilt Lazy Loading je Tool
nur im JS-Ziel; Wasm ist ein optionaler Zusatzbuild ohne Code-Splitting.

**Entscheidung:** **JS bleibt das Primärziel** (P4/UIX-APP-012 gilt dort). Wasm bleibt optional und
wird nicht für Lazy Loading zugesichert; das Abbruchkriterium „Wasm lädt alles eager ⇒ JS als
Primärziel“ ist eingetreten. Kein neuer ADR nötig, aber ein Hinweis in ADR-0005 und in der Spec.
