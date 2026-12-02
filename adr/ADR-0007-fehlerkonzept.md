# ADR-0007: Fehlerkonzept

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag   Klasse: C   Datum: 2026-12-01
Betrifft: Q1, P2

## Entscheidung

**Erwartete Fehler** werden als `Result<T>` (`Ok`/`Err`) mit **`sealed AppException`** zurückgegeben;
Logik schluckt keine Fehler und liefert keine stillen Defaults. **Programmierfehler** werfen
(`StateError`/`ArgumentError`) und werden global gefangen.

- `AppException`-Varianten: `Validation` (Feld, Grund), `Unsupported` (Fähigkeit/Server), `Io`
  (Datei/Netz), `Timeout`, `Internal`. Jede trägt einen stabilen `code` (i18n-Schlüssel) und
  optionale `fields`.
- **UI entscheidet** über die Darstellung: Inline-Hinweis am Feld, `GcwNotice`, Dialog oder
  `GcwErrorView`; der Rahmen bietet eine `ErrorBoundary` je Tool-Seite.
- **Global:** `ErrorCenter` installiert `FlutterError.onError`, `PlatformDispatcher.onError` und
  `ErrorWidget.builder` (kein roter Bildschirm). Ein Bericht ist **Opt-in**, wird vor dem Senden
  angezeigt und redigiert (keine Eingabewerte, keine sensiblen Felder).
- **Server:** `Result.Err` → 400/422/404/409/429/504/500 mit `application/problem+json` (ADR-0010).
- **Logging:** `AppLog` statt `print`; kein leeres `catch`, kein `// ignore` ohne Grund.

## Kontext

Der Bestand hat 209 `try`, 174 `catch`, **52 leere** `catch`; `i18n` liefert bei fehlendem Schlüssel
`''`; Fehler werden ad hoc als Snackbar/Dialog gezeigt; `ErrorWidget.builder` ist nicht gesetzt, ein
Widget-Fehler führt zum roten Bildschirm. Q1 verlangt typisierte Fehler, UI-Entscheidung und einen
globalen Fang mit optionalem Bericht.

## Optionen

| Option | Deckt IDs ab | Wartbarkeit | Abhängigkeiten | Migration | Web/Performance |
|---|---|---|---|---|---|
| 1. Status quo (null/'' + Ad-hoc-Meldungen) | Q1 nein | Fehler unsichtbar | keine | keine | unverändert |
| 2. **`Result`/`AppException` + Boundary/Center + Opt-in-Bericht** | Q1, P2 | explizit, testbar | keine | Tools anpassen | minimal |
| 3. Nur globale Exception-Handler | Q1 teilweise | UI kann nicht unterscheiden | keine | gering | minimal |

## Begründung

Option 3 fängt Abstürze, erlaubt aber keine fachliche Reaktion („Eingabe fehlt" vs. „nicht
unterstützt"). Option 1 ist der heutige Zustand. Option 2 trennt erwartete von unerwarteten Fehlern,
macht Fehlerpfade testbar und lässt sich auf HTTP abbilden. `sealed` erzwingt vollständige
Behandlung im `switch`.

## Konsequenzen und Risiken

- **Tool-Logik wird angefasst**: Rückgaben von `null`/`''` werden zu `Err`; das ist ein mechanischer,
  aber breiter Umbau (familienweise).
- **Fehlertexte** werden i18n-Schlüssel (ADR-0008); fehlende Schlüssel sind Build-Fehler, nicht `''`.
- **Bericht** darf keine sensiblen Felder enthalten (ADR-0004); die Redaktion wird getestet.
- **Kein Overhead für triviale Funktionen**: Eine reine Berechnung darf weiter einen Wert liefern;
  `Result` gilt an Tool-Grenzen und bei erwartbaren Fehlern (Division durch Null, ungültige Eingabe).

## Umkehrbarkeit / Überprüfen, wenn

Hoch: `Result`/`AppException` sind interne Typen; die UI-Darstellung ist austauschbar. Überprüfen,
wenn der Umbau je Familie mehr als einen Tag kostet oder wenn `Result` in der Logik dominiert, wo ein
einfacher Wert reicht.

## Annahmen

Q1 (Anforderung), D12 (Test-Harnisch: erwartete Fehler über `h.errors.take<T>()`). Keine neuen
Annahmen.
