# Spike S-4b / S-1b – Generator mit 1.056 Definitionen und Server ohne Flutter

Hinweis: KI-unterstützter Entwurf, nicht reviewt

**Frage (S-4b):** Funktioniert die Generator-Mechanik aus ADR-0021 bei **echter** Größe – 1.056
Tool-Ordner mit Definition, Datendatei und Logik –, ohne dass Definitionen Daten importieren, und
bleibt der Lauf unter 30 s? (T1, T2, ADR-0021/0026)

**Frage (S-1b):** Lässt sich derselbe Kern mit `dart compile exe` zu einem eigenständigen Server
kompilieren, ohne Flutter? (P2, ADR-0002/0010)

**Code:** Dart-Paket ohne Abhängigkeiten mit **1.056** generierten Tool-Ordnern
(`lib/tools/cat_NNNN/tool_NNNN/`): `definition.dart` (nur Metadaten-Konstante), `data.dart` (200
Symbolzeilen) und `run.dart` (importiert `data.dart`). `lib/tool/gen.dart` scannt die Ordner, schreibt
`.dart_tool/gen/bootstrap.dart` mit 1.056 Importen **nur der Definitionen**, führt ihn aus, sammelt die
Metadaten als JSON und schreibt `lib/registry.g.dart`; `--check` vergleicht. `bin/server.dart` nutzt
`dart:io` und liefert `/health`, `/tools`, `/run`, 404 als JSON.

**Ergebnis (2026-12-01, Dart 3.14.0):**

```
generated: 1056 Einträge, scan 182ms, bootstrap 1385ms, total 1572ms
check-ok:  1056 Einträge, scan 169ms, bootstrap 1426ms
definition.dart importiert data.dart: 0 von 1056
dart compile exe: 5,1s → server.exe 6,6 MB
/health {"status":"ok"} · /tools {"count":1056,...} · /run {"type":"number","value":200}
/nope → 404 (JSON)
```

**Ergebnis in 3 Zeilen:** 1.056 Definitionen werden in **1,6 s** gescannt und gebootstrappt; keine
Definition zieht Daten nach. Der Server kompiliert in 5,1 s zu einer 6,6-MB-Exe, die ohne Flutter-SDK
läuft und Fehler als JSON/404 abbildet. Damit sind Skalierung und Trennung „Metadaten → Lader →
Daten“ belegt.

**Entscheidung:** ADR-0021 und ADR-0026 bestätigt (Generator ohne Analyzer, Bootstrap nur mit
Definitionen). ADR-0002/0010 bestätigt (Kern eigenständig kompilierbar). Kein neuer ADR.

**Grenze:** Der Spike beweist die **Mechanik**, nicht die echten Metadaten (Titel, Suche, i18n). Der
Lauf mit den realen 1.056 Definitionen gehört ins Prototyp.
